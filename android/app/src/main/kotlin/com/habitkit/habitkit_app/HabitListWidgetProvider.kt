package com.habitkit.habitkit_app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.widget.RemoteViews
import android.widget.RemoteViewsService
import es.antonborri.home_widget.HomeWidgetBackgroundReceiver
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale

/** Scrollable 7-day widget: a taller widget shows more habits. */
open class HabitListWidgetProvider : HomeWidgetProvider() {
    /** Maximum rows; 0 shows every habit. */
    protected open val limit = 0

    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager,
                          appWidgetIds: IntArray, widgetData: SharedPreferences) {
        val dark = widgetData.getBoolean("habit_widget_is_dark", true)
        appWidgetIds.forEach { id ->
            val views = RemoteViews(context.packageName, R.layout.habit_list_widget)
            views.setInt(R.id.list_root, "setBackgroundResource",
                if (dark) R.drawable.widget_bg else R.drawable.widget_bg_light)
            // The data URI keeps the 4-habit and full lists as separate adapters.
            val adapter = Intent(context, HabitListService::class.java)
                .putExtra("limit", limit)
                .putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, id)
                .setData(Uri.parse("habitkit://list?limit=$limit&widget=$id"))
            views.setRemoteAdapter(R.id.list, adapter)
            // Title: the 4-habit widget picks habits, the full list opens the app.
            views.setOnClickPendingIntent(R.id.title,
                if (limit > 0) WidgetConfigActivity.open(context, id) else es.antonborri.home_widget.HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java))

            // Each cell fills its own URI into this shared broadcast.
            val tap = Intent(context, HomeWidgetBackgroundReceiver::class.java)
            tap.action = "es.antonborri.home_widget.action.BACKGROUND"
            views.setPendingIntentTemplate(R.id.list, PendingIntent.getBroadcast(context, 0, tap,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_MUTABLE))

            views.setEmptyView(R.id.list, R.id.empty)
            drawHeader(views, widgetData, dark, id)

            appWidgetManager.updateAppWidget(id, views)
            appWidgetManager.notifyAppWidgetViewDataChanged(id, R.id.list)
        }
    }

    /** Fills the weekday/date columns and today's score. */
    private fun drawHeader(views: RemoteViews, data: SharedPreferences, dark: Boolean, widgetId: Int) {
        val strong = if (dark) -1 else -16777216
        val muted = 0xFF8E8E93.toInt()
        val accent = if (dark) 0xFF9B98FF.toInt() else 0xFF6C63FF.toInt()
        // Two-tone wordmark, matching the other widgets
        val title = android.text.SpannableString("Habitkit")
        title.setSpan(android.text.style.ForegroundColorSpan(strong), 0, 5, 0)
        title.setSpan(android.text.style.ForegroundColorSpan(accent), 5, 8, 0)
        views.setTextViewText(R.id.title, title)
        views.setTextColor(R.id.score, accent)

        intArrayOf(R.id.h0, R.id.h1, R.id.h2, R.id.h3, R.id.h4, R.id.h5, R.id.h6).forEachIndexed { i, head ->
            val day = Calendar.getInstance().apply { add(Calendar.DAY_OF_YEAR, i - 6) }
            val label = SimpleDateFormat("EEEEE", Locale.getDefault()).format(day.time)
            views.setTextViewText(head, label)
            views.setTextColor(head, if (i == 6) strong else muted)
        }

        val habits = habitsFor(data, limit, widgetId)
        val today = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Calendar.getInstance().time)
        val done = (0 until habits.length()).count {
            habits.getJSONObject(it).optJSONArray("done")?.toString()?.contains(today) == true
        }
        views.setTextViewText(R.id.score, "$done/${habits.length()} today")
    }
}

/** All habits, or the ones picked for the small widget (else the first few). */
private fun habitsFor(data: SharedPreferences, limit: Int, widgetId: Int): JSONArray {
    val all = JSONArray(data.getString("list_habits", "[]"))
    if (limit == 0) return all
    val rows = (0 until all.length()).map { all.getJSONObject(it) }
    val ids = (data.getString("widget_ids_$widgetId", null)
        ?: data.getString("summary_ids", "") ?: "").split(",")
    val picked = ids.mapNotNull { id -> rows.find { it.optString("id") == id } }
    return JSONArray(picked.ifEmpty { rows }.take(limit))
}

class HabitListService : RemoteViewsService() {
    override fun onGetViewFactory(intent: Intent): RemoteViewsFactory =
        Rows(applicationContext, intent.getIntExtra("limit", 0),
            intent.getIntExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, 0))
}

/** Builds one row per habit from the JSON saved by Flutter. */
private class Rows(private val context: Context, private val limit: Int,
                   private val widgetId: Int) : RemoteViewsService.RemoteViewsFactory {
    private var habits = JSONArray()
    private var dark = true
    private var rowPadding = 0

    /** Sizes rows so only whole ones show; extra habits scroll. */
    private fun fitRows() {
        val height = AppWidgetManager.getInstance(context).getAppWidgetOptions(widgetId)
            .getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 180)
        val space = height - 50 // Header and outer padding, in dp
        val visible = minOf(space / 26, habits.length()).coerceAtLeast(1)
        val rowHeight = (space / visible).coerceIn(22, 44)
        rowPadding = ((rowHeight - 22) / 2 * context.resources.displayMetrics.density).toInt()
    }
    private val cells = intArrayOf(R.id.d0, R.id.d1, R.id.d2, R.id.d3, R.id.d4, R.id.d5, R.id.d6)

    override fun onDataSetChanged() {
        val data = HomeWidgetPlugin.getData(context)
        habits = habitsFor(data, limit, widgetId)
        dark = data.getBoolean("habit_widget_is_dark", true)
        fitRows()
    }

    override fun getViewAt(position: Int): RemoteViews {
        val row = RemoteViews(context.packageName, R.layout.habit_list_row)
        val habit = habits.optJSONObject(position) ?: JSONObject()
        val color = habit.optLong("color").toInt()
        val done = habit.optJSONArray("done") ?: JSONArray()
        val doneDays = (0 until done.length()).map { done.getString(it) }.toSet()

        row.setViewPadding(R.id.row, 0, rowPadding, 0, rowPadding)
        row.setTextViewText(R.id.name, habit.optString("name"))
        val icon = habit.optString("icon")
        row.setImageViewBitmap(R.id.icon, android.graphics.BitmapFactory.decodeFile(icon))
        row.setInt(R.id.ring, "setColorFilter", if (dark) -1 else -16777216)
        row.setInt(R.id.ring, "setImageAlpha", 165) // Soft outline for today
        row.setTextColor(R.id.name, if (dark) -1 else -16777216)

        // Oldest day on the left, today on the right.
        cells.forEachIndexed { i, cell ->
            val day = Calendar.getInstance().apply { add(Calendar.DAY_OF_YEAR, i - 6) }
            val key = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(day.time)
            row.setInt(cell, "setColorFilter", color)
            // Unfinished days are faded.
            row.setInt(cell, "setImageAlpha", if (key in doneDays) 255 else 46)
            val uri = Uri.parse("habitkit://toggle?id=${Uri.encode(habit.optString("id"))}&date=$key")
            row.setOnClickFillInIntent(cell, Intent().setData(uri))
        }
        return row
    }

    override fun getCount() = habits.length()
    override fun getViewTypeCount() = 1 // One row layout
    override fun getItemId(position: Int) = position.toLong()
    override fun hasStableIds() = false
    override fun getLoadingView(): RemoteViews? = null
    override fun onCreate() {}
    override fun onDestroy() {}
}
