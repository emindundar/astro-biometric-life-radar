package com.example.astro

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.widget.RemoteViews
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale

/** The finished card of the day on the home screen; see lib/src/core/home_widget.dart. */
class PiloWidget : AppWidgetProvider() {
    /** Another time zone or clock may mean another day. */
    override fun onReceive(context: Context, intent: Intent) {
        val clockMoved = intent.action == Intent.ACTION_TIMEZONE_CHANGED || intent.action == Intent.ACTION_TIME_CHANGED
        super.onReceive(context, if (clockMoved) updateIntent(context) else intent)
    }

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        ids.forEach { manager.updateAppWidget(it, views(context, manager.getAppWidgetOptions(it))) }
        // At midnight a new card waits. Ten minutes is the shortest window Android allows without
        // the exact alarm permission; a plain set() may come an hour late.
        val midnight = Calendar.getInstance().apply {
            add(Calendar.DAY_OF_YEAR, 1)
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 1)
        }
        (context.getSystemService(Context.ALARM_SERVICE) as AlarmManager)
            .setWindow(AlarmManager.RTC, midnight.timeInMillis, 10 * 60 * 1000L, PendingIntent.getBroadcast(
                context, 0, updateIntent(context), PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
            ))
    }

    override fun onAppWidgetOptionsChanged(context: Context, manager: AppWidgetManager, id: Int, options: Bundle) =
        manager.updateAppWidget(id, views(context, options))

    companion object {
        private fun saved(context: Context) = context.getSharedPreferences("widget", Context.MODE_PRIVATE)

        private fun updateIntent(context: Context) = Intent(context, PiloWidget::class.java)
            .setAction(AppWidgetManager.ACTION_APPWIDGET_UPDATE)
            .putExtra(
                AppWidgetManager.EXTRA_APPWIDGET_IDS,
                AppWidgetManager.getInstance(context).getAppWidgetIds(ComponentName(context, PiloWidget::class.java)),
            )

        fun show(context: Context, card: Map<String, String>?) {
            saved(context).edit().clear().apply { card?.forEach { (key, value) -> putString(key, value) } }.apply()
            context.sendBroadcast(updateIntent(context))
        }

        private fun views(context: Context, options: Bundle): RemoteViews {
            val card = saved(context)
            val today = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
            val energy = if (card.getString("day", null) == today) card.getString("energy", null) else null
            val (pilo, back) = when (energy) {
                "low" -> R.drawable.pilo_low to R.drawable.widget_low
                "mid" -> R.drawable.pilo_mid to R.drawable.widget_mid
                "high" -> R.drawable.pilo_high to R.drawable.widget_high
                else -> R.drawable.pilo_hello to R.drawable.widget_ready
            }
            val wide = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 250) >= 200
            val views = RemoteViews(context.packageName, if (wide) R.layout.widget_wide else R.layout.widget_small)
            views.setInt(R.id.widget, "setBackgroundResource", back)
            views.setImageViewResource(R.id.pilo, pilo)
            views.setTextViewText(
                R.id.title,
                if (energy == null) context.getString(R.string.widget_title) else card.getString("title", ""),
            )
            if (wide) {
                views.setTextViewText(
                    R.id.text,
                    if (energy == null) context.getString(R.string.widget_text) else card.getString("text", ""),
                )
            }
            views.setOnClickPendingIntent(
                R.id.widget,
                PendingIntent.getActivity(
                    context, 0, Intent(context, MainActivity::class.java).setAction(Intent.ACTION_MAIN)
                        .addCategory(Intent.CATEGORY_LAUNCHER).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                    PendingIntent.FLAG_IMMUTABLE,
                ),
            )
            return views
        }
    }
}
