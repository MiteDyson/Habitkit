package com.habitkit.habitkit_app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.BitmapFactory
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import java.io.File

class SingleHabitWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.single_habit_widget).apply {
                // Tapping the widget body opens the Choose a Habit screen
                val configIntent = HomeWidgetLaunchIntent.getActivity(
                    context,
                    MainActivity::class.java,
                    Uri.parse("habitkit://widget-config")
                )
                setOnClickPendingIntent(R.id.single_widget_root, configIntent)

                val habitId = widgetData.getString("single_habit_widget_id", null)
                if (!habitId.isNullOrEmpty()) {
                    // Tapping the top-right check button completes/toggles today in background
                    val toggleIntent = HomeWidgetBackgroundIntent.getBroadcast(
                        context,
                        Uri.parse("habitkit://toggle?id=$habitId")
                    )
                    setOnClickPendingIntent(R.id.single_widget_toggle_btn, toggleIntent)
                    setViewVisibility(R.id.single_widget_toggle_btn, View.VISIBLE)
                } else {
                    setViewVisibility(R.id.single_widget_toggle_btn, View.GONE)
                }

                val imagePath = widgetData.getString("single_habit_widget_image", null)
                val isDark = widgetData.getBoolean("habit_widget_is_dark", true)
                val title = widgetData.getString("single_habit_widget_title", "Habitkit")
                val subtitle = widgetData.getString(
                    "single_habit_widget_subtitle",
                    "Tap to choose a habit"
                )

                setInt(
                    R.id.single_widget_root,
                    "setBackgroundResource",
                    if (isDark) R.drawable.widget_bg else R.drawable.widget_bg_light
                )
                setTextColor(
                    R.id.single_widget_title,
                    if (isDark) 0xFFFFFFFF.toInt() else 0xFF000000.toInt()
                )
                setTextColor(
                    R.id.single_widget_subtitle,
                    if (isDark) 0xFF8E8E93.toInt() else 0xFF666666.toInt()
                )

                val imageFile = if (imagePath != null) File(imagePath) else null
                if (imageFile != null && imageFile.exists()) {
                    val bitmap = BitmapFactory.decodeFile(imageFile.absolutePath)
                    if (bitmap != null) {
                        setImageViewBitmap(R.id.single_widget_image, bitmap)
                        setViewVisibility(R.id.single_widget_image, View.VISIBLE)
                        setViewVisibility(R.id.single_widget_placeholder, View.GONE)
                    } else {
                        setTextViewText(R.id.single_widget_title, title)
                        setTextViewText(R.id.single_widget_subtitle, subtitle)
                        setViewVisibility(R.id.single_widget_image, View.GONE)
                        setViewVisibility(R.id.single_widget_placeholder, View.VISIBLE)
                    }
                } else {
                    setTextViewText(R.id.single_widget_title, title)
                    setTextViewText(R.id.single_widget_subtitle, subtitle)
                    setViewVisibility(R.id.single_widget_image, View.GONE)
                    setViewVisibility(R.id.single_widget_placeholder, View.VISIBLE)
                }
            }

            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
