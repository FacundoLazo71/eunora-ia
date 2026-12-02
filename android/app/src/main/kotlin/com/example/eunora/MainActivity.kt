package com.example.eunora

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.content.Intent
import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.pm.PackageManager
import android.os.Build
import android.provider.Settings
import com.example.eunora.usage.UsageCaptureRuntime

class MainActivity : FlutterActivity() {
    private var resumed = false
    private var noticeChannel: MethodChannel? = null
    private var permissionResult: MethodChannel.Result? = null
    private var pendingNoticeId: String? = null
    private val notificationManager get() = getSystemService(NOTIFICATION_SERVICE) as NotificationManager

    private fun notificationsAllowed(): Boolean =
        (Build.VERSION.SDK_INT < 33 || checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED) &&
            (Build.VERSION.SDK_INT < 24 || notificationManager.areNotificationsEnabled())

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == 4021) {
            permissionResult?.success(notificationsAllowed())
            permissionResult = null
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val id = intent.getStringExtra("eunora_notice_id") ?: return
        intent.removeExtra("eunora_notice_id")
        pendingNoticeId = id
        noticeChannel?.invokeMethod("opened", id, object : MethodChannel.Result {
            override fun success(result: Any?) { if (pendingNoticeId == id) pendingNoticeId = null }
            override fun error(errorCode: String, errorMessage: String?, errorDetails: Any?) {}
            override fun notImplemented() {}
        })
    }

    private fun showNotice(id: String, title: String, body: String) {
        val manager = notificationManager
        val channelId = "eunora_demo_interventions"
        if (Build.VERSION.SDK_INT >= 26) {
            val channel = NotificationChannel(channelId, "Intervenciones de Eunora", NotificationManager.IMPORTANCE_HIGH)
            channel.description = "Recordatorios para recuperar el foco"
            manager.createNotificationChannel(channel)
            if (manager.getNotificationChannel(channelId)?.importance == NotificationManager.IMPORTANCE_NONE) {
                throw IllegalStateException("Notification channel disabled")
            }
        }
        val target = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP
            putExtra("eunora_notice_id", id)
        }
        val tap = PendingIntent.getActivity(this, 4022, target,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        val builder = if (Build.VERSION.SDK_INT >= 26) Notification.Builder(this, channelId) else Notification.Builder(this)
        builder.setSmallIcon(android.R.drawable.ic_dialog_info)
            .setContentTitle(title).setContentText(body)
            .setStyle(Notification.BigTextStyle().bigText(body))
            .setContentIntent(tap).setAutoCancel(true).setOngoing(false)
            .setCategory(Notification.CATEGORY_REMINDER)
            .setVisibility(Notification.VISIBILITY_PRIVATE)
            .setPriority(Notification.PRIORITY_HIGH)
            .setDefaults(Notification.DEFAULT_ALL)
        if (Build.VERSION.SDK_INT >= 26) builder.setTimeoutAfter(60_000L)
        manager.notify(4022, builder.build())
    }
    override fun onResume() { super.onResume(); resumed = true }
    override fun onPause() { resumed = false; super.onPause() }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        noticeChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "eunora/demo_notifications")
        noticeChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "requestPermission" -> {
                    if (Build.VERSION.SDK_INT >= 33 && checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) {
                        if (permissionResult != null) result.success(false)
                        else {
                            permissionResult = result
                            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 4021)
                        }
                    } else result.success(notificationsAllowed())
                }
                "show" -> {
                    try {
                        if (!notificationsAllowed()) throw SecurityException("Notifications disabled")
                        showNotice(call.argument<String>("id")!!, call.argument<String>("title")!!, call.argument<String>("body")!!)
                        result.success(null)
                    } catch (e: Exception) { result.error("notice_unavailable", "No pudimos mostrar el aviso.", null) }
                }
                "takeOpened" -> {
                    val id = pendingNoticeId ?: intent?.getStringExtra("eunora_notice_id")
                    pendingNoticeId = null
                    intent?.removeExtra("eunora_notice_id")
                    result.success(id)
                }
                else -> result.notImplemented()
            }
        }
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
