package com.dearday.dear_day

import android.Manifest
import android.app.Activity
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.speech.RecognitionListener
import android.speech.RecognitionSupport
import android.speech.RecognitionSupportCallback
import android.speech.RecognizerIntent
import android.speech.SpeechRecognizer
import androidx.annotation.RequiresApi
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

/**
 * Turns one sentence into text with Android's recogniser that works on the device itself.
 * The general recogniser may send what was said to a server, so it is never used, not even when this one is missing.
 */
class Speech(private val activity: Activity, messenger: BinaryMessenger) : EventChannel.StreamHandler {
    private var recogniser: SpeechRecognizer? = null
    private var events: EventChannel.EventSink? = null
    private var said = ""

    init {
        EventChannel(messenger, "dear_day/speech/heard").setStreamHandler(this)
        MethodChannel(messenger, "dear_day/speech").setMethodCallHandler { call, result ->
            when (call.method) {
                "available" -> result.success(available())
                "fetch" -> result.success(Build.VERSION.SDK_INT >= 33 && available() && fetch())
                else -> result.notImplemented()
            }
        }
    }

    private fun available() = Build.VERSION.SDK_INT >= 31 && SpeechRecognizer.isOnDeviceRecognitionAvailable(activity)

    override fun onListen(arguments: Any?, sink: EventChannel.EventSink) {
        stop()
        events = sink
        said = ""
        when {
            !available() -> trouble("other")
            activity.checkSelfPermission(Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED -> begin()
            else -> activity.requestPermissions(arrayOf(Manifest.permission.RECORD_AUDIO), REQUEST)
        }
    }

    override fun onCancel(arguments: Any?) = stop()

    fun onPermission(request: Int, results: IntArray) {
        if (request != REQUEST || events == null || recogniser != null) return
        if (results.firstOrNull() == PackageManager.PERMISSION_GRANTED) begin() else trouble("notAllowed")
    }

    /** Nothing is heard while the app is not in front. */
    fun onHidden() {
        if (recogniser != null) trouble("nothingHeard")
    }

    private fun stop() {
        events = null
        recogniser?.destroy()
        recogniser = null
    }

    private fun tell(vararg what: Pair<String, Any>) {
        events?.success(mapOf(*what))
    }

    private fun trouble(why: String) {
        tell("trouble" to why)
        stop()
    }

    private fun begin() {
        if (Build.VERSION.SDK_INT < 31) return trouble("other")
        val own = SpeechRecognizer.createOnDeviceSpeechRecognizer(activity)
        recogniser = own
        own.setRecognitionListener(Ear(own))
        if (Build.VERSION.SDK_INT >= 33) choose(own) else own.startListening(sentence(INDIAN))
    }

    /** Listens in Indian English, or in another English when the device does not know that one. */
    @RequiresApi(33)
    private fun choose(own: SpeechRecognizer) {
        own.checkRecognitionSupport(sentence(INDIAN), activity.mainExecutor, object : RecognitionSupportCallback {
            override fun onSupportResult(support: RecognitionSupport) {
                if (recogniser !== own) return
                val there = support.installedOnDeviceLanguages
                val language = there.firstOrNull { it.equals(INDIAN, ignoreCase = true) }
                    ?: there.firstOrNull { it.startsWith("en") }
                val canGet = support.supportedOnDeviceLanguages + support.pendingOnDeviceLanguages
                when {
                    language != null -> own.startListening(sentence(language))
                    canGet.any { it.startsWith("en") } -> trouble("noPackage")
                    else -> own.startListening(sentence(INDIAN))
                }
            }

            // Some recognisers cannot say what they know. Listening then tells.
            override fun onError(error: Int) {
                if (recogniser === own) own.startListening(sentence(INDIAN))
            }
        })
    }

    @RequiresApi(33)
    private fun fetch(): Boolean {
        val own = SpeechRecognizer.createOnDeviceSpeechRecognizer(activity)
        own.triggerModelDownload(sentence(INDIAN))
        // The device goes on by itself. The connection to it must stay until it has got the request.
        activity.window.decorView.postDelayed({ own.destroy() }, 10_000)
        return true
    }

    private fun sentence(language: String) = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH)
        .putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
        .putExtra(RecognizerIntent.EXTRA_LANGUAGE, language)
        .putExtra(RecognizerIntent.EXTRA_PREFER_OFFLINE, true)
        .putExtra(RecognizerIntent.EXTRA_PARTIAL_RESULTS, true)

    private inner class Ear(private val own: SpeechRecognizer) : RecognitionListener {
        private fun words(from: Bundle?) =
            from?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)?.firstOrNull().orEmpty()

        override fun onPartialResults(partialResults: Bundle?) {
            val now = words(partialResults)
            if (recogniser !== own || now.isBlank()) return
            said = now
            tell("words" to now)
        }

        override fun onResults(results: Bundle?) {
            if (recogniser !== own) return
            val all = words(results).ifBlank { said }
            if (all.isBlank()) return trouble("nothingHeard")
            tell("words" to all, "done" to true)
            stop()
        }

        // About -2 when it is quiet and 10 when it is loud.
        override fun onRmsChanged(rmsdB: Float) {
            if (recogniser === own) tell("level" to ((rmsdB + 2) / 12).toDouble().coerceIn(0.0, 1.0))
        }

        override fun onError(error: Int) {
            if (recogniser !== own) return
            // What was understood until then is shown for checking anyway.
            if (said.isNotBlank()) {
                tell("words" to said, "done" to true)
                return stop()
            }
            trouble(
                when (error) {
                    SpeechRecognizer.ERROR_NO_MATCH, SpeechRecognizer.ERROR_SPEECH_TIMEOUT -> "nothingHeard"
                    SpeechRecognizer.ERROR_INSUFFICIENT_PERMISSIONS -> "notAllowed"
                    12, 13 -> "noPackage" // the language is not supported, or not on the device yet
                    else -> "other"
                },
            )
        }

        override fun onReadyForSpeech(params: Bundle?) {}
        override fun onBeginningOfSpeech() {}
        override fun onBufferReceived(buffer: ByteArray?) {}
        override fun onEndOfSpeech() {}
        override fun onEvent(eventType: Int, params: Bundle?) {}
    }

    private companion object {
        const val REQUEST = 4711
        const val INDIAN = "en-IN"
    }
}
