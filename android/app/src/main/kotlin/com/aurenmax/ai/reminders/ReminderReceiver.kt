package com.aurenmax.ai.reminders

import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.core.app.NotificationCompat
import com.aurenmax.ai.MainActivity
import com.aurenmax.ai.R
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId
import org.json.JSONArray
import org.json.JSONObject

class ReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val scheduler = DeviceReminders(context)
        try {
            when (intent.action) {
                FIRE -> scheduler.deliver(intent.getIntExtra("id", 0), intent.getLongExtra("at", 0))
                Intent.ACTION_MY_PACKAGE_REPLACED -> {
                    scheduler.cancelLegacy()
                    scheduler.reschedule()
                }
                Intent.ACTION_BOOT_COMPLETED, Intent.ACTION_TIMEZONE_CHANGED,
                Intent.ACTION_TIME_CHANGED -> scheduler.reschedule()
            }
        } catch (_: Exception) {
            // An unreadable or unavailable schedule must not post a reminder.
        }
    }

    internal companion object {
        const val FIRE = "com.aurenmax.ai.reminders.FIRE"
    }
}

internal class DeviceReminders(private val context: Context) {
    private val prefs = context.getSharedPreferences("reminder_clock_v1", Context.MODE_PRIVATE)
    private val alarms = context.getSystemService(AlarmManager::class.java)
    private val notifications = context.getSystemService(NotificationManager::class.java)

    fun replace(config: JSONObject) {
        val next = active(config)
        if (next.isNotEmpty() && Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            notifications.createNotificationChannel(
                NotificationChannel(
                    CHANNEL, config.getString("channelName"), NotificationManager.IMPORTANCE_DEFAULT,
                ).apply { description = config.getString("channelDescription") },
            )
        }
        val edit = prefs.edit().putString("config", config.toString())
        for (id in IDS) {
            edit.remove("at_$id")
            if (next.none { it.getInt("id") == id }) {
                notifications.cancel(id)
                if (next.isEmpty()) edit.remove("handled_$id")
            }
        }
        check(edit.commit())
        cancelLegacy()
        reschedule()
    }

    fun cancelLegacy() {
        for (id in IDS) {
            val target = Intent().setClassName(
                context, "com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver",
            )
            PendingIntent.getBroadcast(
                context, id, target, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_NO_CREATE,
            )?.let { legacy ->
                alarms.cancel(legacy)
                legacy.cancel()
            }
        }
        context.getSharedPreferences("scheduled_notifications", Context.MODE_PRIVATE)
            .edit().clear().apply()
    }

    fun reschedule() {
        val config = read()
        val enabled = config?.let(::active).orEmpty()
        for (id in IDS) {
            val reminder = enabled.firstOrNull { it.getInt("id") == id }
            if (reminder == null) cancel(id) else schedule(reminder)
        }
    }

    fun deliver(id: Int, epoch: Long) {
        if (id !in IDS || epoch <= 0 || prefs.getLong("at_$id", 0) != epoch) return
        val config = read() ?: return
        val reminder = active(config).firstOrNull { it.getInt("id") == id } ?: return
        val zone = ZoneId.systemDefault()
        val planned = Instant.ofEpochMilli(epoch)
        val plannedDate = planned.atZone(zone).toLocalDate()
        val requested = reminder.getInt("minuteOfDay")
        val now = Instant.now()
        if (now.isBefore(planned) || ReminderClock.occurrence(plannedDate, requested, zone) != planned) {
            schedule(reminder)
            return
        }
        // Mark even a suppressed notification as handled for the original date.
        check(prefs.edit().putString("handled_$id", plannedDate.toString()).commit())
        try {
            if (notifications.areNotificationsEnabled() && ReminderClock.canDeliver(
                    now, planned, requested, zone, config.getInt("quietStart"), config.getInt("quietEnd"),
                )
            ) {
                post(reminder)
            }
        } catch (_: SecurityException) {
            // Permission may be revoked between the check and notify().
        } finally {
            schedule(reminder)
        }
    }

    private fun post(reminder: JSONObject) {
        val openApp = PendingIntent.getActivity(
            context, 0,
            Intent(context, MainActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP),
            PendingIntent.FLAG_IMMUTABLE,
        )
        notifications.notify(
            reminder.getInt("id"),
            NotificationCompat.Builder(context, CHANNEL)
                .setSmallIcon(R.drawable.ic_stat_notify)
                .setContentTitle(reminder.getString("title"))
                .setContentText(reminder.getString("body"))
                .setContentIntent(openApp)
                .setAutoCancel(true)
                .build(),
        )
    }

    private fun schedule(reminder: JSONObject) {
        val id = reminder.getInt("id")
        val handled = prefs.getString("handled_$id", null)?.let(LocalDate::parse)
        val epoch = ReminderClock.next(
            Instant.now(), reminder.getInt("minuteOfDay"), ZoneId.systemDefault(), handled,
        ).toEpochMilli()
        check(prefs.edit().putLong("at_$id", epoch).commit())
        val pending = PendingIntent.getBroadcast(
            context, id, intent(id).putExtra("at", epoch),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, epoch, pending)
    }

    private fun cancel(id: Int) {
        prefs.edit().remove("at_$id").apply()
        PendingIntent.getBroadcast(
            context, id, intent(id), PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_NO_CREATE,
        )?.let { pending ->
            alarms.cancel(pending)
            pending.cancel()
        }
    }

    private fun intent(id: Int) =
        Intent(context, ReminderReceiver::class.java).setAction(ReminderReceiver.FIRE).putExtra("id", id)

    private fun read(): JSONObject? =
        prefs.getString("config", null)?.let { runCatching { JSONObject(it) }.getOrNull() }

    private fun active(config: JSONObject): List<JSONObject> {
        val start = config.getInt("quietStart")
        val end = config.getInt("quietEnd")
        require(start in 0..1439 && end in 0..1439)
        val entries = config.optJSONArray("reminders") ?: JSONArray()
        return (0 until entries.length()).map { entries.getJSONObject(it) }.filter { entry ->
            val minute = entry.getInt("minuteOfDay")
            entry.getInt("id") in IDS && minute in 0..1439 && !ReminderClock.blocks(minute, start, end)
        }.distinctBy { it.getInt("id") }.take(2)
    }

    private companion object {
        const val CHANNEL = "reminders"
        val IDS = 1..3
    }
}
