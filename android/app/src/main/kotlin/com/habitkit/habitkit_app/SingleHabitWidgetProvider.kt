package com.habitkit.habitkit_app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.graphics.*
import android.net.Uri
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale

/** One habit per widget: 5-day, heatmap or month depending on size. */
class SingleHabitWidgetProvider : HomeWidgetProvider() {
    private val days = intArrayOf(R.id.s0, R.id.s1, R.id.s2, R.id.s3, R.id.s4)
    private fun key(day: Calendar) = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(day.time)
    private fun daysAgo(n: Int) = Calendar.getInstance().apply { add(Calendar.DAY_OF_YEAR, -n) }

    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager,
                          appWidgetIds: IntArray, widgetData: SharedPreferences) {
        val dark = widgetData.getBoolean("habit_widget_is_dark", true)
        val all = JSONArray(widgetData.getString("list_habits", "[]"))
        val habits = (0 until all.length()).map { all.getJSONObject(it) }

        appWidgetIds.forEach { id ->
            // This widget's own pick, else the app default, else the first habit.
            val wanted = widgetData.getString("single_widget_$id", null)
                ?: widgetData.getString("single_habit_widget_id", null)
            val habit = habits.find { it.optString("id") == wanted } ?: habits.firstOrNull()
            val views = RemoteViews(context.packageName, R.layout.single_habit_widget)
            views.setInt(R.id.single_widget_root, "setBackgroundResource",
                if (dark) R.drawable.widget_bg else R.drawable.widget_bg_light)
            views.setOnClickPendingIntent(R.id.single_widget_root, WidgetConfigActivity.open(context, id))

            views.setViewVisibility(R.id.single_widget_title, if (habit == null) View.VISIBLE else View.GONE)
            views.setViewVisibility(R.id.single_widget_toggle_btn, if (habit == null) View.GONE else View.VISIBLE)
            views.setViewVisibility(R.id.single_widget_days, View.GONE)

            if (habit != null) {
                val options = appWidgetManager.getAppWidgetOptions(id)
                val width = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 180)
                val height = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 110)
                val mode = when {
                    height < 130 -> 0                   // one row: 5 days
                    width >= 300 && height >= 330 -> 2  // about 4x4: month
                    else -> 1                           // heatmap
                }
                views.setImageViewBitmap(R.id.single_widget_image,
                    draw(context, habit, width, height, mode, dark))

                val habitId = Uri.encode(habit.optString("id"))
                fun toggle(date: String) = HomeWidgetBackgroundIntent.getBroadcast(
                    context, Uri.parse("habitkit://toggle?id=$habitId&date=$date"))
                views.setOnClickPendingIntent(R.id.single_widget_toggle_btn, toggle(key(daysAgo(0))))
                if (mode == 0) {
                    views.setViewVisibility(R.id.single_widget_days, View.VISIBLE)
                    days.forEachIndexed { i, cell ->
                        views.setOnClickPendingIntent(cell, toggle(key(daysAgo(4 - i))))
                    }
                }
            }
            appWidgetManager.updateAppWidget(id, views)
        }
    }

    /** Draws the card in dp so it always fills the widget exactly. */
    private fun draw(context: Context, habit: JSONObject, width: Int, height: Int,
                     mode: Int, dark: Boolean): Bitmap {
        val scale = minOf(context.resources.displayMetrics.density, 2.5f)
        val bitmap = Bitmap.createBitmap((width * scale).toInt(), (height * scale).toInt(), Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap).apply { scale(scale, scale) }
        val paint = Paint(Paint.ANTI_ALIAS_FLAG)
        val strong = if (dark) Color.WHITE else Color.BLACK
        val color = habit.optLong("color").toInt()
        val done = habit.optJSONArray("done") ?: JSONArray()
        val doneDays = (0 until done.length()).map { done.getString(it) }.toSet()
        val w = width.toFloat()
        val h = height.toFloat()

        fun box(r: RectF, fill: Int, radius: Float) {
            paint.style = Paint.Style.FILL
            paint.color = fill
            canvas.drawRoundRect(r, radius, radius, paint)
        }
        fun outline(r: RectF, radius: Float) {
            paint.style = Paint.Style.STROKE
            paint.strokeWidth = 1.2f
            paint.color = (strong and 0x00FFFFFF) or (0xA6 shl 24)
            canvas.drawRoundRect(r, radius, radius, paint)
        }
        fun text(s: String, x: Float, y: Float, size: Float, fill: Int, align: Paint.Align = Paint.Align.LEFT) {
            paint.style = Paint.Style.FILL
            paint.color = fill
            paint.textSize = size
            paint.textAlign = align
            paint.typeface = Typeface.DEFAULT_BOLD
            canvas.drawText(s, x, y, paint)
        }
        /** A day square: faded until completed; today always outlined. */
        fun day(r: RectF, date: String, today: Boolean, radius: Float) {
            box(r, if (date in doneDays) color else (color and 0x00FFFFFF) or (0x2E shl 24), radius)
            if (today) outline(r, radius)
        }

        // Header: icon, name, today's check
        BitmapFactory.decodeFile(habit.optString("icon"))?.let {
            canvas.drawBitmap(it, null, RectF(10f, 10f, 36f, 36f), paint)
        }
        paint.textSize = 13f
        paint.typeface = Typeface.DEFAULT_BOLD
        val name = habit.optString("name")
        val fit = paint.breakText(name, true, w - 84f, null)
        text(if (fit < name.length) name.take(maxOf(fit - 1, 0)) + "\u2026" else name, 43f, 28f, 13f, strong)

        val today = key(daysAgo(0))
        val check = RectF(w - 35f, 11f, w - 11f, 35f)
        if (today in doneDays) box(check, color, 8f) else outline(check, 8f)
        text("\u2713", check.centerX(), 28f, 15f,
            if (today in doneDays) Color.BLACK else (strong and 0x00FFFFFF) or (0x66 shl 24), Paint.Align.CENTER)

        val top = 44f
        val pad = 10f
        when (mode) {
            0 -> { // Five days ending today
                val cell = (w - 2 * pad - 4 * 6f) / 5
                for (i in 0..4) {
                    val date = daysAgo(4 - i)
                    val x = pad + i * (cell + 6f)
                    val r = RectF(x, top, x + cell, h - pad)
                    day(r, key(date), i == 4, 8f)
                    val label = SimpleDateFormat("EE d", Locale.getDefault()).format(date.time)
                    text(label, r.centerX(), r.centerY() + 4f, 10f,
                        if (key(date) in doneDays) Color.BLACK else strong, Paint.Align.CENTER)
                }
            }
            1 -> { // Heatmap: as many weeks as fit
                val gap = 2.5f
                val cell = (h - top - pad - 6 * gap) / 7
                val weeks = maxOf(1, ((w - 2 * pad + gap) / (cell + gap)).toInt())
                val left = (w - weeks * cell - (weeks - 1) * gap) / 2
                val sinceMonday = (daysAgo(0).get(Calendar.DAY_OF_WEEK) + 5) % 7
                for (col in 0 until weeks) for (row in 0..6) {
                    val ago = (weeks - 1 - col) * 7 + sinceMonday - row
                    if (ago < 0) continue // future
                    val x = left + col * (cell + gap)
                    val y = top + row * (cell + gap)
                    day(RectF(x, y, x + cell, y + cell), key(daysAgo(ago)), ago == 0, cell / 4)
                }
            }
            else -> { // Current month
                val now = Calendar.getInstance()
                val first = (now.clone() as Calendar).apply { set(Calendar.DAY_OF_MONTH, 1) }
                val lead = (first.get(Calendar.DAY_OF_WEEK) + 5) % 7
                val count = now.getActualMaximum(Calendar.DAY_OF_MONTH)
                val rows = (lead + count + 6) / 7
                val cw = (w - 2 * pad - 6 * 5f) / 7
                val ch = (h - top - pad - (rows - 1) * 5f) / rows
                for (n in 1..count) {
                    val slot = lead + n - 1
                    val x = pad + (slot % 7) * (cw + 5f)
                    val y = top + (slot / 7) * (ch + 5f)
                    val date = (first.clone() as Calendar).apply { set(Calendar.DAY_OF_MONTH, n) }
                    day(RectF(x, y, x + cw, y + ch), key(date), n == now.get(Calendar.DAY_OF_MONTH), 7f)
                }
            }
        }
        return bitmap
    }

    /** Redraws as soon as the user resizes the widget. */
    override fun onAppWidgetOptionsChanged(context: Context, manager: AppWidgetManager,
                                           id: Int, newOptions: Bundle) {
        onUpdate(context, manager, intArrayOf(id), HomeWidgetPlugin.getData(context))
    }
}
