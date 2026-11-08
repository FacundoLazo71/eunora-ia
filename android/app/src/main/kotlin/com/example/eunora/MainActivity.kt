package com.example.eunora

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.content.Intent
import android.provider.Settings
import com.example.eunora.usage.UsageCaptureRuntime

class MainActivity : FlutterActivity() {
    private var resumed = false
    override fun onResume() { super.onResume(); resumed = true }
    override fun onPause() { resumed = false; super.onPause() }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val runtime = UsageCaptureRuntime.get(this)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "eunora/usage_capture").setMethodCallHandler { call, result ->
            if (call.method == "openSettings") {
                try { startActivity(Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS)); result.success(null) }
                catch (_: RuntimeException) { result.error("settings_unavailable", "No pudimos abrir el acceso de uso de Android.", null) }
                return@setMethodCallHandler
            }
            val args = call.arguments as? Map<*, *> ?: emptyMap<Any, Any>()
            val foreground = resumed && args["foreground"] == true
            runtime.dispatch({
                when (call.method) {
                    "status" -> runtime.status(args["owner"] as? String)
                    "configure" -> runtime.configure(args["owner"] as String, args["focus_id"] as? String,
                        (args["work_end_ms"] as? Number)?.toLong(), args["allowed"] == true, foreground)
                    "pause" -> runtime.pause(args["owner"] as String, args["paused"] == true, (args["expected_pause_version"] as? Number)?.toLong())
                    "stop" -> runtime.stop("checking", (args["at_ms"] as? Number)?.toLong() ?: System.currentTimeMillis())
                    "waitForConsent" -> runtime.waitForConsent()
                    else -> throw IllegalArgumentException("Unsupported capture method")
                }
            }) { value, error ->
                if (error == null) result.success(value)
                else result.error("capture_unavailable", "No pudimos actualizar la captura local.", null)
            }
        }
    }
}
