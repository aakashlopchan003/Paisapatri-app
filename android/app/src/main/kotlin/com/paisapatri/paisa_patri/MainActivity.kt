package com.paisapatri.paisa_patri

import android.content.ActivityNotFoundException
import android.content.Intent
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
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
