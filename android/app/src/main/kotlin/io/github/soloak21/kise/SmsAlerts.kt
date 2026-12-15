package io.github.soloak21.kise

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import android.provider.Telephony
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat

/** Mirrors providerForSender() in lib/core/sms/providers.dart. */
object BankSenders {
    private val separators = Regex("[\\s\\-_.]")
    private val phoneNumber = Regex("^\\+?\\d{9,}$")

    fun normalize(s: String) = s.lowercase().replace(separators, "")

    /** The alias of [aliases] that [address] belongs to, or null for personal numbers and other senders. */
    fun match(address: String, aliases: Collection<String>): String? {
        val s = normalize(address)
        if (s.isEmpty() || phoneNumber.matches(s)) return null
        if (s in aliases) return s
        return aliases.firstOrNull { it.length >= 4 && !it.all(Char::isDigit) && s.startsWith(it) }
    }
}

/**
 * Shows a notification the moment a bank or wallet SMS arrives, while Kise is closed.
 *
 * The encrypted database cannot be opened here (it may need the passphrase or a biometric
 * prompt), so the alert is built from the message alone and nothing is stored. The app
 * imports the message as usual the next time it is opened. The settings this reads hold no
 * financial data: an on/off flag, the bank sender names and the translated labels.
 */
class SmsReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Telephony.Sms.Intents.SMS_RECEIVED_ACTION) return
        if (MainActivity.inForeground) return // The open app imports it live instead.
        val cfg = Alerts.load(context) ?: return
        val parts = Telephony.Sms.Intents.getMessagesFromIntent(intent) ?: return
        for ((sender, msgs) in parts.groupBy { it.originatingAddress ?: "" }) {
            val alias = BankSenders.match(sender, cfg.names.keys) ?: continue
            val body = msgs.joinToString("") { it.messageBody ?: "" }
            Alerts.show(context, cfg, cfg.names[alias] ?: sender, body)
        }
    }
}

object Alerts {
    private const val PREFS = "kise_alerts"
    private const val CHANNEL = "transactions"

    class Config(val names: Map<String, String>, val hide: Boolean, val publicText: String, val channel: String)

    fun save(context: Context, on: Boolean, hide: Boolean, senders: Map<String, String>, publicText: String, channel: String) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            .putBoolean("on", on)
            .putBoolean("hide", hide)
            .putString("senders", senders.entries.joinToString("\n") { "${it.key}\t${it.value}" })
            .putString("public", publicText)
            .putString("channel", channel)
            .apply()
        if (on) ensureChannel(context, channel)
    }

    fun load(context: Context): Config? {
        val p = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        if (!p.getBoolean("on", false)) return null
        val names = (p.getString("senders", "") ?: "").lines().mapNotNull {
            val i = it.indexOf('\t'); if (i <= 0) null else it.substring(0, i) to it.substring(i + 1)
        }.toMap()
        return Config(names, p.getBoolean("hide", false), p.getString("public", "") ?: "", p.getString("channel", "") ?: "")
    }

    private fun ensureChannel(context: Context, name: String) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val nm = context.getSystemService(NotificationManager::class.java)
        val ch = NotificationChannel(CHANNEL, name.ifEmpty { "Transactions" }, NotificationManager.IMPORTANCE_DEFAULT)
        ch.lockscreenVisibility = NotificationCompat.VISIBILITY_PRIVATE
        nm.createNotificationChannel(ch)
    }

    private val notice = Regex(
        "\\b(otp|one[- ]time password|verification code|password|pin code|failed|unsuccessful|insufficient|declined)\\b",
        RegexOption.IGNORE_CASE
    )
    private val figure = Regex(
        "(?:ETB|Birr|Br\\.?)\\s*(\\d[\\d,]*(?:\\.\\d+)?)|(\\d[\\d,]*(?:\\.\\d+)?)\\s*(?:ETB|Birr|ብር)",
        RegexOption.IGNORE_CASE
    )
    private val creditWords = Regex(
        "credited|received|deposited (?:in)?to your|has been deposited|refund|reversed|ተቀብለዋል|ገቢ",
        RegexOption.IGNORE_CASE
    )
    private val debitWords = Regex(
        "debited|transferred|sent|paid|withdraw|recharged|purchase|ልከዋል|ከፍለዋል|ተቀንሷል",
        RegexOption.IGNORE_CASE
    )
    private val skipBefore = listOf("balance", "charge", "vat", "fee", "total")

    /** "+ETB 1,200.00" / "−ETB 400.00"; null when the message is not a transaction. */
    fun summary(body: String): String? {
        if (body.length > 2000 || notice.containsMatchIn(body)) return null
        val amount = figure.findAll(body).firstOrNull { m ->
            val tail = body.substring(maxOf(0, m.range.first - 30), m.range.first).lowercase()
            skipBefore.none { tail.contains(it) }
        }?.let { it.groupValues[1].ifEmpty { it.groupValues[2] } } ?: return null
        val c = creditWords.find(body)?.range?.first ?: Int.MAX_VALUE
        val d = debitWords.find(body)?.range?.first ?: Int.MAX_VALUE
        if (c == Int.MAX_VALUE && d == Int.MAX_VALUE) return null
        val value = amount.replace(",", "").toDoubleOrNull() ?: return null
        val sign = if (c < d) "+" else "−"
        return "$sign ETB ${String.format(java.util.Locale.US, "%,.2f", value)}"
    }

    fun show(context: Context, cfg: Config, provider: String, body: String) {
        val text = summary(body) ?: return
        if (!NotificationManagerCompat.from(context).areNotificationsEnabled()) return
        ensureChannel(context, cfg.channel)
        val open = PendingIntent.getActivity(
            context, 0,
            Intent(context, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )
        // On the lock screen only "Kise · New transaction" shows; the amount needs an unlocked phone.
        val public = NotificationCompat.Builder(context, CHANNEL)
            .setSmallIcon(R.drawable.ic_stat_kise)
            .setContentTitle("Kise")
            .setContentText(cfg.publicText)
            .build()
        val n = NotificationCompat.Builder(context, CHANNEL)
            .setSmallIcon(R.drawable.ic_stat_kise)
            .setColor(0xFF0E7A5A.toInt())
            .setContentTitle(provider)
            .setContentText(if (cfg.hide) cfg.publicText else text)
            .setVisibility(NotificationCompat.VISIBILITY_PRIVATE)
            .setPublicVersion(public)
            .setCategory(NotificationCompat.CATEGORY_STATUS)
            .setAutoCancel(true)
            .setContentIntent(open)
            .build()
        try {
            NotificationManagerCompat.from(context).notify((System.currentTimeMillis() and 0x7fffffff).toInt(), n)
        } catch (_: SecurityException) {
            // Notification permission withdrawn between the check and the call.
        }
    }
}
