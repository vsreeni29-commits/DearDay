package com.dearday.penkeyboard;

import android.content.Intent;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.provider.Settings;
import android.speech.RecognitionService;
import android.speech.RecognitionSupport;
import android.speech.RecognizerIntent;
import android.speech.SpeechRecognizer;
import android.util.Log;
import java.util.ArrayList;

/**
 * A pretend recogniser for the device check. It never listens. It "hears" the sentence in the global
 * setting pretend_ear, a few words at first and then all of it. Without one it hears nothing.
 */
public class PretendEar extends RecognitionService {
    private static final String TAG = "PretendEar";
    private final Handler later = new Handler(Looper.getMainLooper());

    private static Bundle words(String text) {
        Bundle all = new Bundle();
        ArrayList<String> guesses = new ArrayList<>();
        guesses.add(text);
        all.putStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION, guesses);
        return all;
    }

    private interface Say {
        void run() throws Exception;
    }

    private void in(long ms, Say what) {
        later.postDelayed(() -> {
            try {
                what.run();
            } catch (Exception e) {
                Log.i(TAG, "failed: " + e);
            }
        }, ms);
    }

    @Override
    protected void onStartListening(Intent intent, Callback app) {
        Log.i(TAG, "listens in " + intent.getStringExtra(RecognizerIntent.EXTRA_LANGUAGE)
                + ", offline " + intent.getBooleanExtra(RecognizerIntent.EXTRA_PREFER_OFFLINE, false));
        String sentence = Settings.Global.getString(getContentResolver(), "pretend_ear");
        in(100, () -> app.readyForSpeech(new Bundle()));
        in(300, () -> app.rmsChanged(6));
        if (sentence == null) {
            in(1500, () -> app.error(SpeechRecognizer.ERROR_NO_MATCH));
            return;
        }
        in(600, () -> app.partialResults(words(sentence.substring(0, sentence.indexOf(' ')))));
        in(2500, () -> app.results(words(sentence)));
    }

    @Override
    protected void onCancel(Callback app) {
        Log.i(TAG, "cancelled");
        later.removeCallbacksAndMessages(null);
    }

    @Override
    protected void onStopListening(Callback app) {
        Log.i(TAG, "stopped");
    }

    @Override
    public void onCheckRecognitionSupport(Intent intent, SupportCallback app) {
        app.onSupportResult(new RecognitionSupport.Builder().addInstalledOnDeviceLanguage("en-IN").build());
    }
}
