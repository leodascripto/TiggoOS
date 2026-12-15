package org.tiggoos.auto.assistant

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.content.pm.PackageManager
import android.text.format.DateUtils
import org.tiggoos.auto.R
import java.util.Locale

/**
 * Car notifications on the phone (and on a paired smartwatch, which mirrors phone notifications).
 * The last values Android Auto reported are kept in app-private storage so they survive the trip.
 */
object CarNotifier {
    private const val CHANNEL = "car"
    private const val PREFS = "car_last"
    const val ID_FUEL = 1

    fun remember(ctx: Context, fuelPct: Float?, rangeKm: Float?, odometerKm: Float?) {
        val e = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
        fuelPct?.let { e.putFloat("fuel", it).putLong("fuel_at", System.currentTimeMillis()) }
        rangeKm?.let { e.putFloat("range", it) }
        odometerKm?.let { e.putFloat("odometer", it) }
        e.apply()
    }

    /** fuel notification from the last reading; says so when there is none yet */
    fun notifyFuel(ctx: Context, low: Boolean = false) {
        val p = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val text = if (!p.contains("fuel")) ctx.getString(R.string.notif_fuel_none)
        else buildString {
            append(ctx.getString(R.string.car_say_fuel, fmt(p.getFloat("fuel", 0f))))
            if (p.contains("range")) append(" ").append(ctx.getString(R.string.car_say_range, fmt(p.getFloat("range", 0f))))
            if (low) append(" ").append(ctx.getString(R.string.car_say_fuel_low))
            val at = p.getLong("fuel_at", 0L)
            append(" ").append(ctx.getString(R.string.notif_read_at,
                DateUtils.getRelativeTimeSpanString(at, System.currentTimeMillis(), DateUtils.MINUTE_IN_MILLIS)))
        }
        post(ctx, ID_FUEL, ctx.getString(R.string.notif_fuel_title), text)
    }

    private fun post(ctx: Context, id: Int, title: String, text: String) {
        if (ctx.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED &&
            android.os.Build.VERSION.SDK_INT >= 33) return
        val nm = ctx.getSystemService(NotificationManager::class.java)
        nm.createNotificationChannel(NotificationChannel(CHANNEL, ctx.getString(R.string.notif_channel),
            NotificationManager.IMPORTANCE_DEFAULT))
        nm.notify(id, Notification.Builder(ctx, CHANNEL)
            .setSmallIcon(R.drawable.ic_car)
            .setContentTitle(title)
            .setContentText(text)
            .setStyle(Notification.BigTextStyle().bigText(text))
            .setCategory(Notification.CATEGORY_STATUS)
            .setAutoCancel(true)
            .build())
    }

    private fun fmt(v: Float) = String.format(Locale.getDefault(), "%.0f", v)
}
