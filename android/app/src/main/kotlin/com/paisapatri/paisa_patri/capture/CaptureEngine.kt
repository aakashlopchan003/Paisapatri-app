package com.paisapatri.paisa_patri.capture

import android.content.Context
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel

/**
 * Runs the Dart function `captureMain` with no screen, so payments are saved
 * even when the app is closed. Notifications wait in memory until Dart is
 * ready; they are never written to disk here. Use from the main thread only.
 */
class CaptureEngine(context: Context, private val onSaved: () -> Unit) {
    private val engine: FlutterEngine
    private val channel: MethodChannel
    private val waiting = mutableListOf<Map<String, Any>>()
    private var ready = false

    init {
        val app = context.applicationContext
        val loader = FlutterInjector.instance().flutterLoader()
        loader.startInitialization(app)
        loader.ensureInitializationComplete(app, null)

        engine = FlutterEngine(app)
        channel = MethodChannel(engine.dartExecutor.binaryMessenger, "paisapatri/capture_background")
        channel.setMethodCallHandler { call, result ->
            if (call.method == "ready") {
                ready = true
                waiting.forEach(::deliver)
                waiting.clear()
                result.success(null)
            } else {
                result.notImplemented()
            }
        }
        engine.dartExecutor.executeDartEntrypoint(
            DartExecutor.DartEntrypoint(loader.findAppBundlePath(), "captureMain"),
        )
    }

    fun send(notification: Map<String, Any>) {
        if (ready) deliver(notification) else waiting.add(notification)
    }

    fun destroy() = engine.destroy()

    private fun deliver(notification: Map<String, Any>) {
        channel.invokeMethod(
            "notification",
            notification,
            object : MethodChannel.Result {
                override fun success(result: Any?) {
                    if (result == "saved") onSaved()
                }

                override fun error(code: String, message: String?, details: Any?) = Unit

                override fun notImplemented() = Unit
            },
        )
    }
}
