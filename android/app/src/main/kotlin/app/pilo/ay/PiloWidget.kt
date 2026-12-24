package app.pilo.ay

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.os.Bundle
import android.widget.RemoteViews
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale

class PiloWidget : AppWidgetProvider() {
    override fun onReceive(context: Context, intent: Intent) {
        val clockMoved = intent.action == Intent.ACTION_TIMEZONE_CHANGED || intent.action == Intent.ACTION_TIME_CHANGED
        super.onReceive(context, if (clockMoved) updateIntent(context) else intent)
    }

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        ids.forEach { manager.updateAppWidget(it, views(context, manager.getAppWidgetOptions(it))) }
        val now = System.currentTimeMillis()
        val scene = (listOf(0) + Hour.begins + 24).map { hour ->
            Calendar.getInstance().apply {
                set(Calendar.HOUR_OF_DAY, 0)
                set(Calendar.MINUTE, 0)
                set(Calendar.SECOND, 1)
                add(Calendar.DAY_OF_YEAR, hour / 24)
                set(Calendar.HOUR_OF_DAY, hour % 24)
            }.timeInMillis
        }.first { it > now }
        val hour = 60 * 60 * 1000L
        val next = if (saved(context).contains("falls")) minOf(scene, (now / hour + 1) * hour + 1000) else scene
        (context.getSystemService(Context.ALARM_SERVICE) as AlarmManager)
            .setWindow(AlarmManager.RTC, next, 10 * 60 * 1000L, PendingIntent.getBroadcast(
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

        private fun falling(saved: SharedPreferences): String? {
            val (start, hours) = saved.getString("falls", null)?.split(":")?.takeIf { it.size == 2 } ?: return null
            val from = start.toLongOrNull() ?: return null
            val hour = Math.floorDiv(System.currentTimeMillis() / 1000 - from, 3600L)
            return when (hours.getOrNull(hour.toInt())) {
                'r' -> "rain"
                's' -> "snow"
                't' -> "storm"
                else -> null
            }
        }

        private fun views(context: Context, options: Bundle): RemoteViews {
            val saved = saved(context)
            val today = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
            val falls = falling(saved)
            val weather = when (falls) {
                "rain" -> R.string.widget_rain
                "snow" -> R.string.widget_snow
                "storm" -> R.string.widget_storm
                else -> null
            }?.let { context.getString(it, saved.getString("city", "")) }
            val card = Card(
                title = saved.getString("title $today", null) ?: context.getString(R.string.widget_title),
                text = saved.getString("text $today", null) ?: context.getString(R.string.widget_text),
                moon = weather ?: saved.getString("moon $today", null) ?: context.getString(R.string.widget_today),
                sky = saved.getString("sky $today", null)?.split(",")?.mapNotNull { it.toDoubleOrNull() }.orEmpty(),
                energy = if (saved.getString("day", null) == today) saved.getString("energy", null) else null,
                falls = falls,
            )
            val width = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 0).takeIf { it > 0 } ?: 158
            val height = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 0).takeIf { it > 0 } ?: 158
            val views = RemoteViews(context.packageName, R.layout.widget)
            views.setImageViewBitmap(R.id.widget_day, Scenery(context, card, width, height, isDark = false).draw())
            views.setImageViewBitmap(R.id.widget_night, Scenery(context, card, width, height, isDark = true).draw())
            views.setContentDescription(R.id.widget, "${card.moon}. ${card.title}. ${card.text}")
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
