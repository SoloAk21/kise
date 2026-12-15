package io.github.soloak21.kise

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

/**
 * Home-screen widget: one figure ("Today you can spend", or net worth) and an add button.
 *
 * The app writes the already formatted text here whenever its data changes; amounts follow
 * the app's "hide amounts" switch, so a hidden figure shows as dots on the home screen too.
 */
class KiseWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        for (id in ids) manager.updateAppWidget(id, views(context))
    }

    companion object {
        private const val PREFS = "kise_widget"

        fun save(context: Context, label: String, value: String, sub: String) {
            val p = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            if (p.getString("label", null) == label && p.getString("value", null) == value &&
                p.getString("sub", null) == sub
            ) return
            p.edit().putString("label", label).putString("value", value).putString("sub", sub).apply()
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, KiseWidget::class.java))
            if (ids.isNotEmpty()) for (id in ids) manager.updateAppWidget(id, views(context))
        }

        private fun open(context: Context, action: String?, code: Int): PendingIntent {
            val i = Intent(context, MainActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
            if (action != null) i.putExtra(MainActivity.EXTRA_ACTION, action)
            return PendingIntent.getActivity(
                context, code, i, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
            )
        }

        private fun views(context: Context): RemoteViews {
            val p = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            return RemoteViews(context.packageName, R.layout.kise_widget).apply {
                setTextViewText(R.id.widget_label, (p.getString("label", null) ?: "Kise").uppercase())
                setTextViewText(R.id.widget_value, p.getString("value", null) ?: "—")
                setTextViewText(R.id.widget_sub, p.getString("sub", null) ?: "")
                setOnClickPendingIntent(R.id.widget_root, open(context, null, 10))
                setOnClickPendingIntent(R.id.widget_add, open(context, "add", 11))
            }
        }
    }
}
