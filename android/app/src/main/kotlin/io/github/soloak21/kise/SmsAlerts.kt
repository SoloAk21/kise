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

    private const val BUDGET_CHANNEL = "budgets"
    private const val GROUP = "io.github.soloak21.kise.TX"
    private const val SUMMARY_ID = 1

    class Config(
        val names: Map<String, String>, val hide: Boolean, val publicText: String, val channel: String,
        val balanceLabel: String,
    )

    fun save(
        context: Context, on: Boolean, hide: Boolean, senders: Map<String, String>, publicText: String,
        channel: String, balanceLabel: String,
    ) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            .putBoolean("on", on)
            .putBoolean("hide", hide)
            .putString("senders", senders.entries.joinToString("\n") { "${it.key}\t${it.value}" })
            .putString("public", publicText)
            .putString("channel", channel)
            .putString("balance", balanceLabel)
            .apply()
        if (on) ensureChannel(context, channel)
    }

    fun load(context: Context): Config? {
        val p = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        if (!p.getBoolean("on", false)) return null
        val names = (p.getString("senders", "") ?: "").lines().mapNotNull {
            val i = it.indexOf('\t'); if (i <= 0) null else it.substring(0, i) to it.substring(i + 1)
        }.toMap()
        return Config(
            names, p.getBoolean("hide", false), p.getString("public", "") ?: "", p.getString("channel", "") ?: "",
            p.getString("balance", "") ?: "",
        )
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
    private val balanceFigure = Regex(
        "balance[^\\d]{0,40}?(\\d[\\d,]*(?:\\.\\d+)?)", RegexOption.IGNORE_CASE
    )

    class Parsed(val credit: Boolean, val amount: String, val balance: String?)

    private fun etb(v: String): String? =
        v.replace(",", "").toDoubleOrNull()?.let { "ETB ${String.format(java.util.Locale.US, "%,.2f", it)}" }

    /** "+ ETB 1,200.00" / "− ETB 400.00"; null when the message is not a transaction. */
    fun summary(body: String): String? = parse(body)?.let { "${if (it.credit) "+" else "−"} ${it.amount}" }

    fun parse(body: String): Parsed? {
        if (body.length > 2000 || notice.containsMatchIn(body)) return null
        val amount = figure.findAll(body).firstOrNull { m ->
            val tail = body.substring(maxOf(0, m.range.first - 30), m.range.first).lowercase()
            skipBefore.none { tail.contains(it) }
        }?.let { it.groupValues[1].ifEmpty { it.groupValues[2] } } ?: return null
        val c = creditWords.find(body)?.range?.first ?: Int.MAX_VALUE
        val d = debitWords.find(body)?.range?.first ?: Int.MAX_VALUE
        if (c == Int.MAX_VALUE && d == Int.MAX_VALUE) return null
        val value = etb(amount) ?: return null
        val balance = balanceFigure.find(body)?.groupValues?.get(1)?.let(::etb)
        return Parsed(c < d, value, balance)
    }

    fun show(context: Context, cfg: Config, provider: String, body: String) {
        val tx = parse(body) ?: return
        val text = "${if (tx.credit) "+" else "−"} ${tx.amount}"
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
        val balance = if (cfg.hide || tx.balance == null) null else "${cfg.balanceLabel} ${tx.balance}"
        val n = NotificationCompat.Builder(context, CHANNEL)
            .setSmallIcon(R.drawable.ic_stat_kise)
            // Green for money in, red for money out: readable at a glance in the shade.
            .setColor(if (tx.credit) 0xFF0E7A5A.toInt() else 0xFFC93C37.toInt())
            .setColorized(false)
            // The amount is the headline; who and what is left go underneath.
            .setContentTitle(if (cfg.hide) provider else text)
            .setContentText(if (cfg.hide) cfg.publicText else listOfNotNull(provider, balance).joinToString("  ·  "))
            .setGroup(GROUP)
            .setShowWhen(true)
            .setVisibility(NotificationCompat.VISIBILITY_PRIVATE)
            .setPublicVersion(public)
            .setCategory(NotificationCompat.CATEGORY_STATUS)
            .setAutoCancel(true)
            .setContentIntent(open)
            .build()
        // Several messages stack under one "Kise" summary instead of filling the shade.
        val summary = NotificationCompat.Builder(context, CHANNEL)
            .setSmallIcon(R.drawable.ic_stat_kise)
            .setColor(0xFF0E7A5A.toInt())
            .setContentTitle("Kise")
            .setContentText(cfg.publicText)
            .setGroup(GROUP)
            .setGroupSummary(true)
            .setVisibility(NotificationCompat.VISIBILITY_PRIVATE)
            .setPublicVersion(public)
            .setAutoCancel(true)
            .setContentIntent(open)
            .build()
        try {
            val nm = NotificationManagerCompat.from(context)
            nm.notify((System.currentTimeMillis() and 0x7fffffff).toInt(), n)
            nm.notify(SUMMARY_ID, summary)
        } catch (_: SecurityException) {
            // Notification permission withdrawn between the check and the call.
        }
    }

    /** A budget warning ("Food: 90% used"), posted by the app when an import crosses a threshold. */
    fun budget(context: Context, id: Int, channelName: String, title: String, text: String) {
        val nm = NotificationManagerCompat.from(context)
        if (!nm.areNotificationsEnabled()) return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            context.getSystemService(NotificationManager::class.java).createNotificationChannel(
                NotificationChannel(BUDGET_CHANNEL, channelName, NotificationManager.IMPORTANCE_DEFAULT)
                    .apply { lockscreenVisibility = NotificationCompat.VISIBILITY_PRIVATE }
            )
        }
        val open = PendingIntent.getActivity(
            context, 2,
            Intent(context, MainActivity::class.java).putExtra(MainActivity.EXTRA_ACTION, "plan")
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )
        val n = NotificationCompat.Builder(context, BUDGET_CHANNEL)
            .setSmallIcon(R.drawable.ic_stat_kise)
            .setColor(0xFFC93C37.toInt())
            .setContentTitle(title)
            .setContentText(text)
            .setVisibility(NotificationCompat.VISIBILITY_PRIVATE)
            .setAutoCancel(true)
            .setContentIntent(open)
            .build()
        try {
            nm.notify(1000 + id, n)
        } catch (_: SecurityException) {
        }
    }
}
