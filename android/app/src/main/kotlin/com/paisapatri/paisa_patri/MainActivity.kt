package com.paisapatri.paisa_patri

import android.content.ActivityNotFoundException
import android.content.Intent
import android.provider.Settings
import com.paisapatri.paisa_patri.capture.PaymentNotificationListener
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "paisapatri/capture")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "openAccessSettings" -> openAccessSettings(result)
                    else -> result.notImplemented()
                }
            }
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, "paisapatri/notifications")
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
                    PaymentNotificationListener.onMoneyNotification = events::success
                }

                override fun onCancel(arguments: Any?) {
                    PaymentNotificationListener.onMoneyNotification = null
                }
            })
    }

    private fun openAccessSettings(result: MethodChannel.Result) {
        try {
            startActivity(Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS))
            result.success(null)
        } catch (e: ActivityNotFoundException) {
            result.error("no_settings", "Notification access settings not found", null)
        }
    }
}
