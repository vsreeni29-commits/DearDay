package com.dearday.dear_day

import android.app.PendingIntent
import android.content.Intent
import com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Android drops an app's waiting reminders when it is force-stopped, which some battery
        // savers do. The reminder package still lists them, so the app asks Android itself.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "dear_day/reminders").setMethodCallHandler { call, result ->
            if (call.method == "isWaiting") {
                val intent = Intent(this, ScheduledNotificationReceiver::class.java)
                val flags = PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE
                result.success(PendingIntent.getBroadcast(this, call.arguments as Int, intent, flags) != null)
            } else {
                result.notImplemented()
            }
        }
    }
}
