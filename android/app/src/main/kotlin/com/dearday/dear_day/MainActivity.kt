package com.dearday.dear_day

import android.content.Intent
import android.view.View
import com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import kotlin.concurrent.thread

class MainActivity : FlutterActivity() {
    private var speech: Speech? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        speech = Speech(this, flutterEngine.dartExecutor.binaryMessenger)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "dear_day/reminders").setMethodCallHandler { call, result ->
            if (call.method == "setAgain") {
                // The reminder package can do this after a restart of the device. Here it is asked to.
                thread {
                    ScheduledNotificationBootReceiver().onReceive(applicationContext, Intent(Intent.ACTION_MY_PACKAGE_REPLACED))
                    runOnUiThread { result.success(null) }
                }
            } else {
                result.notImplemented()
            }
        }
    }

    /**
     * Android lets a pen write only in the view that has its attention. Flutter asks for that only when
     * it raises the keyboard. Until then every stroke of the pen on an open page would be lost.
     */
    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        if (hasFocus) findViewById<View>(FLUTTER_VIEW_ID)?.requestFocus()
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        speech?.onPermission(requestCode, grantResults)
    }

    override fun onStop() {
        speech?.onHidden()
        super.onStop()
    }
}
