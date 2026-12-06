package com.aurenmax.ai.reminders

import android.content.Context
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject

internal class ReminderBridge(context: Context, engine: FlutterEngine) {
    private val channel = MethodChannel(engine.dartExecutor.binaryMessenger, "aurenmax/reminders")
    private val scheduler = DeviceReminders(context.applicationContext)

    init {
        channel.setMethodCallHandler { call, result ->
            if (call.method != "replace") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            try {
                scheduler.replace(JSONObject(call.arguments as Map<*, *>))
                result.success(null)
            } catch (_: Exception) {
                result.error("reminder_schedule_failed", null, null)
            }
        }
    }

    fun dispose() = channel.setMethodCallHandler(null)
}
