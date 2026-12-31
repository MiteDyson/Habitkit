package com.habitkit.habitkit_app

import android.app.Activity
import android.app.AlertDialog
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import es.antonborri.home_widget.HomeWidgetPlugin
import org.json.JSONArray

/** Picks the habit(s) for one widget, so each copy can differ. */
class WidgetConfigActivity : Activity() {
    companion object {
        fun open(context: Context, id: Int): PendingIntent {
            val intent = Intent(context, WidgetConfigActivity::class.java)
                .putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, id)
                .setData(Uri.parse("habitkit://configure/$id"))
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK)
            return PendingIntent.getActivity(context, id, intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val id = intent.getIntExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, 0)
        val result = Intent().putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, id)
        val manager = AppWidgetManager.getInstance(this)
        val provider = manager.getAppWidgetInfo(id)?.provider ?: return finish()
        val single = provider.className == SingleHabitWidgetProvider::class.java.name

        val data = HomeWidgetPlugin.getData(this)
        val all = JSONArray(data.getString("list_habits", "[]"))
        val ids = (0 until all.length()).map { all.getJSONObject(it).optString("id") }
        val names = (0 until all.length()).map { all.getJSONObject(it).optString("name") }.toTypedArray<CharSequence>()

        fun save(key: String, value: String) {
            data.edit().putString(key, value).commit()
            sendBroadcast(Intent(AppWidgetManager.ACTION_APPWIDGET_UPDATE)
                .setComponent(provider)
                .putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, intArrayOf(id)))
            setResult(RESULT_OK, result)
            finish()
        }

        val dialog = AlertDialog.Builder(this, android.R.style.Theme_DeviceDefault_Dialog_Alert)
            .setTitle(if (single) "Choose a habit" else "Choose up to 4 habits")
            .setOnCancelListener { setResult(RESULT_CANCELED, result); finish() }
        if (names.isEmpty()) {
            dialog.setMessage("Open Habitkit and add a habit first.")
        } else if (single) {
            dialog.setItems(names) { _, i -> save("single_widget_$id", ids[i]) }
        } else {
            val checked = BooleanArray(names.size)
            dialog.setMultiChoiceItems(names, checked) { d, i, on ->
                if (on && checked.count { it } > 4) {
                    checked[i] = false
                    (d as AlertDialog).listView.setItemChecked(i, false)
                }
            }
            dialog.setPositiveButton("Save") { _, _ ->
                save("widget_ids_$id", ids.filterIndexed { i, _ -> checked[i] }.joinToString(","))
            }
        }
        dialog.show()
    }
}
