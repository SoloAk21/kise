package io.github.soloak21.kise

import android.app.KeyguardManager
import android.content.Context
import android.content.Intent
import android.graphics.PixelFormat
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.provider.Settings
import android.view.Gravity
import android.view.LayoutInflater
import android.view.MotionEvent
import android.view.View
import android.view.WindowManager
import android.widget.ImageView
import android.widget.TextView

/**
 * A brand-green card drawn over other apps the moment a bank SMS arrives, like a caller-ID card: bank
 * logo, amount, kind, who, reason and account (never the balance), with shortcuts into Kise. Needs the "display over
 * other apps" permission. Never shown on the lock screen, with the screen off, or when amounts
 * are hidden. Swipe it sideways or wait 10 seconds to dismiss it.
 */
object PopupCard {
    private const val PREFS = "kise_alerts"
    private var current: View? = null
    private val main = Handler(Looper.getMainLooper())

    fun allowed(context: Context) = Build.VERSION.SDK_INT < Build.VERSION_CODES.M || Settings.canDrawOverlays(context)

    fun enabled(context: Context) = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getBoolean("popup", false)

    fun setEnabled(context: Context, on: Boolean) =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putBoolean("popup", on).apply()

    fun show(
        context: Context, cfg: Alerts.Config, provider: String, providerId: String?, tx: Alerts.Parsed,
        logo: android.graphics.Bitmap?,
    ) {
        if (cfg.hide || !enabled(context) || !allowed(context)) return
        val km = context.getSystemService(KeyguardManager::class.java)
        val pm = context.getSystemService(PowerManager::class.java)
        if (km?.isKeyguardLocked == true || pm?.isInteractive == false) return
        main.post { attach(context.applicationContext, cfg, provider, providerId, tx, logo) }
    }

    private fun label(cfg: Alerts.Config, i: Int, fallback: String) =
        cfg.labels.getOrNull(i)?.takeIf { it.isNotEmpty() } ?: fallback

    private fun attach(
        context: Context, cfg: Alerts.Config, provider: String, providerId: String?, tx: Alerts.Parsed,
        logo: android.graphics.Bitmap?,
    ) {
        dismiss(context)
        val wm = context.getSystemService(WindowManager::class.java) ?: return
        val v = LayoutInflater.from(context).inflate(R.layout.kise_popup, null)
        val time = java.text.DateFormat.getTimeInstance(java.text.DateFormat.SHORT).format(java.util.Date())

        v.findViewById<TextView>(R.id.pop_meta).text = "$time  ·  $provider"
        v.findViewById<TextView>(R.id.pop_amount).text = "${if (tx.credit) "+" else "−"} ${tx.amount}"
        v.findViewById<TextView>(R.id.pop_kind).apply {
            text = label(cfg, tx.kind, label(cfg, if (tx.credit) 4 else 5, if (tx.credit) "In" else "Out"))
            setTextColor(if (tx.credit) 0xFFBBF7D0.toInt() else 0xFFFFC9C9.toInt())
        }
        if (logo != null) v.findViewById<ImageView>(R.id.pop_logo).setImageBitmap(logo)
        else v.findViewById<TextView>(R.id.pop_initial).apply {
            visibility = View.VISIBLE; text = provider.take(1).uppercase()
        }
        val who = tx.party?.let { "${label(cfg, if (tx.credit) 0 else 1, "")} $it".trim() } ?: provider
        v.findViewById<TextView>(R.id.pop_who).text = who
        v.findViewById<TextView>(R.id.pop_detail).text = listOfNotNull(
            if (tx.party != null) provider else null,
            tx.account,
            tx.reason,
            tx.fee?.let { "${label(cfg, 3, "Fee")} $it" },
        ).joinToString("  ·  ")

        fun open(action: String?) {
            dismiss(context)
            val i = Intent(context, MainActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
            if (action != null) i.putExtra(MainActivity.EXTRA_ACTION, action)
            context.startActivity(i)
        }
        v.findViewById<TextView>(R.id.pop_open).apply { text = label(cfg, 8, "Open Kise"); setOnClickListener { open(null) } }
        v.findViewById<View>(R.id.pop_close).setOnClickListener { dismiss(context) }
        listOf(
            Triple(R.id.pop_act_activity, R.id.pop_act_activity_label, 9) to "activity",
            Triple(R.id.pop_act_add, R.id.pop_act_add_label, 10) to "add",
            Triple(R.id.pop_act_plan, R.id.pop_act_plan_label, 11) to "plan",
        ).forEach { (ids, action) ->
            v.findViewById<TextView>(ids.second).text = label(cfg, ids.third, action)
            v.findViewById<View>(ids.first).setOnClickListener { open(action) }
        }
        v.findViewById<TextView>(R.id.pop_act_hide_label).text = label(cfg, 12, "Stop")
        v.findViewById<View>(R.id.pop_act_hide).setOnClickListener { setEnabled(context, false); dismiss(context) }

        // Swipe sideways to dismiss.
        var downX = 0f
        v.setOnTouchListener { view, e ->
            when (e.action) {
                MotionEvent.ACTION_DOWN -> { downX = e.rawX; false }
                MotionEvent.ACTION_MOVE -> { view.translationX = e.rawX - downX; view.alpha = 1f - minOf(0.8f, kotlin.math.abs(view.translationX) / view.width); true }
                MotionEvent.ACTION_UP, MotionEvent.ACTION_CANCEL -> {
                    if (kotlin.math.abs(view.translationX) > view.width / 3f) dismiss(context)
                    else view.animate().translationX(0f).alpha(1f).setDuration(150).start()
                    true
                }
                else -> false
            }
        }

        val type = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        else @Suppress("DEPRECATION") WindowManager.LayoutParams.TYPE_PHONE
        val lp = WindowManager.LayoutParams(
            WindowManager.LayoutParams.MATCH_PARENT, WindowManager.LayoutParams.WRAP_CONTENT, type,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT,
        ).apply {
            gravity = Gravity.CENTER
            windowAnimations = android.R.style.Animation_Toast
        }
        try {
            wm.addView(v, lp)
            current = v
            v.alpha = 0f; v.translationY = 40f
            v.animate().alpha(1f).translationY(0f).setDuration(220).start()
            main.postDelayed({ if (current === v) dismiss(context) }, 10_000)
        } catch (_: Exception) {
            current = null
        }
    }

    fun dismiss(context: Context) {
        val v = current ?: return
        current = null
        try { context.getSystemService(WindowManager::class.java)?.removeView(v) } catch (_: Exception) {}
    }
}
