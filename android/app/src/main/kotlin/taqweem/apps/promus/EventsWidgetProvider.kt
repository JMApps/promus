package taqweem.apps.promus

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.content.res.Configuration
import android.graphics.Color
import android.os.Build
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONObject

/**
 * Показывает ближайшее предстоящее событие.
 */
abstract class EventsWidgetProvider(
    private val listKey: String
) : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val json = widgetData.getString("widget_events", null)
            ?.let { runCatching { JSONObject(it) }.getOrNull() }

        val list = json?.optJSONArray(listKey)
        val now = System.currentTimeMillis()

        val next = list?.let { array ->
            (0 until array.length())
                .mapNotNull { array.optJSONObject(it) }
                .filter { it.optLong("t") * 1000L > now }
                .minByOrNull { it.optLong("t") }
        }

        val views = RemoteViews(
            context.packageName,
            R.layout.events_widget
        )

        // Открытие приложения по нажатию на виджет.
        context.packageManager
            .getLaunchIntentForPackage(context.packageName)
            ?.let { launchIntent ->

                val pendingIntent = PendingIntent.getActivity(
                    context,
                    0,
                    launchIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or
                            PendingIntent.FLAG_IMMUTABLE
                )

                views.setOnClickPendingIntent(
                    R.id.root,
                    pendingIntent
                )
            }

        if (next == null) {
            views.setTextViewText(
                R.id.name,
                "Нет предстоящих событий"
            )

            views.setViewVisibility(R.id.icon, View.GONE)
            views.setViewVisibility(R.id.time, View.GONE)
            views.setViewVisibility(R.id.timer, View.GONE)

        } else {
            val at = next.optLong("t") * 1000L

            views.setTextViewText(
                R.id.name,
                next.optString("n")
            )

            views.setImageViewResource(
                R.id.icon,
                iconFor(next.optString("k"))
            )

            views.setTextViewText(
                R.id.time,
                next.optString("s")
            )

            views.setViewVisibility(R.id.icon, View.VISIBLE)
            views.setViewVisibility(R.id.time, View.VISIBLE)
            views.setViewVisibility(R.id.timer, View.VISIBLE)

            // Обратный отсчёт.
            views.setChronometerCountDown(
                R.id.timer,
                true
            )

            views.setChronometer(
                R.id.timer,
                SystemClock.elapsedRealtime() + at - now,
                null,
                true
            )

            // Обновление после наступления события.
            scheduleNext(
                context,
                appWidgetIds,
                at + 1000L
            )
        }

        // Автоматическая системная тема.
        applySystemTheme(context, views)

        appWidgetIds.forEach { id ->
            appWidgetManager.updateAppWidget(id, views)
        }
    }

    /**
     * Светлая и тёмная цветовые схемы.
     */
    private fun applySystemTheme(
        context: Context,
        views: RemoteViews
    ) {
        val light = Color.parseColor("#FFF4F1EA")
        val dark = Color.parseColor("#FF252A32")

        val lightText = Color.parseColor("#FF343A40")
        val darkText = Color.parseColor("#FFF1F1F1")

        val lightAccent = Color.parseColor("#FFB78335")
        val darkAccent = Color.parseColor("#FFE7B45F")

        val lightTimer = Color.parseColor("#FFC66B67")
        val darkTimer = Color.parseColor("#FFE58C86")

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {

            views.setColorInt(
                R.id.bg,
                "setColorFilter",
                light,
                dark
            )

            views.setColorInt(
                R.id.name,
                "setTextColor",
                lightText,
                darkText
            )

            views.setColorInt(
                R.id.time,
                "setTextColor",
                lightText,
                darkText
            )

            views.setColorInt(
                R.id.icon,
                "setColorFilter",
                lightAccent,
                darkAccent
            )

            views.setColorInt(
                R.id.timer,
                "setTextColor",
                lightTimer,
                darkTimer
            )

        } else {
            val isDark =
                context.resources.configuration.uiMode and
                        Configuration.UI_MODE_NIGHT_MASK ==
                        Configuration.UI_MODE_NIGHT_YES

            views.setInt(
                R.id.bg,
                "setColorFilter",
                if (isDark) dark else light
            )

            views.setTextColor(
                R.id.name,
                if (isDark) darkText else lightText
            )

            views.setTextColor(
                R.id.time,
                if (isDark) darkText else lightText
            )

            views.setInt(
                R.id.icon,
                "setColorFilter",
                if (isDark) darkAccent else lightAccent
            )

            views.setTextColor(
                R.id.timer,
                if (isDark) darkTimer else lightTimer
            )
        }
    }

    /**
     * Иконки событий.
     */
    private fun iconFor(key: String) = when (key) {
        "fajr" -> R.drawable.ic_widget_sunrise
        "sunrise" -> R.drawable.ic_widget_sunrise
        "dhuhr" -> R.drawable.ic_widget_sun
        "asr" -> R.drawable.ic_widget_sun
        "maghrib" -> R.drawable.ic_widget_sunset
        "isha" -> R.drawable.ic_widget_moon
        "midnight" -> R.drawable.ic_widget_moon
        "lastThird" -> R.drawable.ic_widget_star
        else -> R.drawable.ic_widget_sun
    }

    /**
     * Планирование следующего обновления.
     */
    private fun scheduleNext(
        context: Context,
        ids: IntArray,
        at: Long
    ) {
        val intent = Intent(
            context,
            javaClass
        ).apply {
            action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
            putExtra(
                AppWidgetManager.EXTRA_APPWIDGET_IDS,
                ids
            )
        }

        val pending = PendingIntent.getBroadcast(
            context,
            0,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or
                    PendingIntent.FLAG_IMMUTABLE
        )

        val alarms = context.getSystemService(
            AlarmManager::class.java
        )

        if (
            Build.VERSION.SDK_INT < Build.VERSION_CODES.S ||
            alarms.canScheduleExactAlarms()
        ) {
            alarms.setExactAndAllowWhileIdle(
                AlarmManager.RTC_WAKEUP,
                at,
                pending
            )
        } else {
            alarms.setAndAllowWhileIdle(
                AlarmManager.RTC_WAKEUP,
                at,
                pending
            )
        }
    }
}

class PrayerWidgetProvider :
    EventsWidgetProvider("prayers")

class SunnahWidgetProvider :
    EventsWidgetProvider("sunnah")