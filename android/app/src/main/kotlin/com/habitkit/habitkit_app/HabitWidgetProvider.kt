package com.habitkit.habitkit_app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.graphics.BitmapFactory
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import java.io.File

class HabitWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.habit_widget).apply {
                // Tap widget to launch Habitkit
                val launchIntent = Intent(context, MainActivity::class.java).apply {
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                }
                val pendingIntent = PendingIntent.getActivity(
                    context,
                    0,
                    launchIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
                setOnClickPendingIntent(R.id.widget_root, pendingIntent)

                val imagePath = widgetData.getString("habit_widget_image", null)
                val isDark = widgetData.getBoolean("habit_widget_is_dark", true)
                val title = widgetData.getString("habit_widget_title", "Habitkit")
                val subtitle = widgetData.getString(
                    "habit_widget_subtitle",
                    "Open app to sync your habits"
                )

                setInt(
                    R.id.widget_root,
                    "setBackgroundResource",
                    if (isDark) R.drawable.widget_bg else R.drawable.widget_bg_light
                )
                setTextColor(
                    R.id.widget_title,
                    if (isDark) 0xFFFFFFFF.toInt() else 0xFF000000.toInt()
                )
                setTextColor(
                    R.id.widget_subtitle,
                    if (isDark) 0xFF8E8E93.toInt() else 0xFF666666.toInt()
                )

                val imageFile = if (imagePath != null) File(imagePath) else null
                if (imageFile != null && imageFile.exists()) {
                    val bitmap = BitmapFactory.decodeFile(imageFile.absolutePath)
                    if (bitmap != null) {
                        setImageViewBitmap(R.id.widget_image, bitmap)
                        setViewVisibility(R.id.widget_image, View.VISIBLE)
                        setViewVisibility(R.id.widget_placeholder, View.GONE)
                    } else {
                        setTextViewText(R.id.widget_title, title)
                        setTextViewText(R.id.widget_subtitle, subtitle)
                        setViewVisibility(R.id.widget_image, View.GONE)
                        setViewVisibility(R.id.widget_placeholder, View.VISIBLE)
                    }
                } else {
                    setTextViewText(R.id.widget_title, title)
                    setTextViewText(R.id.widget_subtitle, subtitle)
                    setViewVisibility(R.id.widget_image, View.GONE)
                    setViewVisibility(R.id.widget_placeholder, View.VISIBLE)
                }
            }

            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
