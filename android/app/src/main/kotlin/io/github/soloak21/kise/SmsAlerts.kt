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
    private val notBank = Regex("gebeya|bet(?:ting)?$|betting|lotter|sport|games?$|promo|offer")

    fun normalize(s: String) = s.lowercase().replace(separators, "")

    /** The alias of [aliases] that [address] belongs to, or null for personal numbers and other senders. */
    fun match(address: String, aliases: Collection<String>): String? {
        val s = normalize(address)
        if (s.isEmpty()) return null
        if (s in aliases) return s // Includes senders the person marked as their bank.
        if (phoneNumber.matches(s)) return null
        if (notBank.containsMatchIn(s)) return null // Same rule as notBankSender in providers.dart.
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
        val cfg = Alerts.load(context) ?: return
        val parts = Telephony.Sms.Intents.getMessagesFromIntent(intent) ?: return
        for ((sender, msgs) in parts.groupBy { it.originatingAddress ?: "" }) {
            val body = msgs.joinToString("") { it.messageBody ?: "" }
            val alias = BankSenders.match(sender, cfg.names.keys)
            // Pretends to be a bank, asks for a PIN, or pushes a link: warn. Nothing is kept.
            val trick = Scam.check(sender, body, bank = alias != null)
            if (trick != null) Alerts.scam(context, cfg, sender, trick)
            if (alias == null || trick != null) continue
            if (cfg.ids[alias] == "muted") continue // The person told Kise to stop reading this sender.
            if (MainActivity.inForeground) continue // The open app imports it live instead.
            Alerts.show(context, cfg, cfg.names[alias] ?: sender, body, cfg.ids[alias])
        }
    }
}

object Alerts {
    private const val PREFS = "kise_alerts"
    private const val CHANNEL = "transactions"

    private const val BUDGET_CHANNEL = "budgets"
    private const val SCAM_CHANNEL = "scams"
    private const val GROUP = "io.github.soloak21.kise.TX"
    private const val SUMMARY_ID = 1

    class Config(
        val names: Map<String, String>, val ids: Map<String, String>, val hide: Boolean, val publicText: String, val channel: String,
        val balanceLabel: String,
        /** Translated "From", "To", "Account", "Fee", "Money in", "Money out". */
        val labels: List<String>,
        /** Someone else's accounts the person removed: "provider|last digits" or "provider|@name". */
        val dropped: List<String> = emptyList(),
    )

    fun save(
        context: Context, on: Boolean, hide: Boolean, senders: Map<String, String>, publicText: String,
        channel: String, balanceLabel: String, labels: List<String>, dropped: List<String> = emptyList(),
    ) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            .putBoolean("on", on)
            .putBoolean("hide", hide)
            .putString("senders", senders.entries.joinToString("\n") { "${it.key}\t${it.value}" })
            .putString("public", publicText)
            .putString("channel", channel)
            .putString("balance", balanceLabel)
            .putString("labels", labels.joinToString("\t"))
            .putString("dropped", dropped.joinToString("\n"))
            .apply()
        if (on) ensureChannel(context, channel)
    }

    fun load(context: Context): Config? {
        val p = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        if (!p.getBoolean("on", false)) return null
        // Each line: alias \t provider-id \u0001 display name.
        val rows = (p.getString("senders", "") ?: "").lines().mapNotNull {
            val i = it.indexOf('\t'); if (i <= 0) null else it.substring(0, i) to it.substring(i + 1)
        }
        val names = rows.associate { (k, v) -> k to v.substringAfter('\u0001') }
        val ids = rows.filter { it.second.contains('\u0001') }.associate { (k, v) -> k to v.substringBefore('\u0001') }
        return Config(
            names, ids, p.getBoolean("hide", false), p.getString("public", "") ?: "", p.getString("channel", "") ?: "",
            p.getString("balance", "") ?: "",
            (p.getString("labels", "") ?: "").split('\t'),
            (p.getString("dropped", "") ?: "").lines().filter { it.contains('|') },
        )
    }

    /** Whether a message belongs to an account the person told Kise to forget. */
    private fun dropped(cfg: Config, providerId: String?, body: String, account: String?): Boolean =
        cfg.dropped.any {
            val key = it.substringAfter('|')
            if (it.substringBefore('|') != providerId) return@any false
            if (key.startsWith("@")) {
                Regex("\\bDear\\s+(?:(?:Mr|Mrs|Ms|Miss|Dr|Ato|W/ro)\\.?\\s+)?" + Regex.escape(key.drop(1)) + "\\b", RegexOption.IGNORE_CASE)
                    .containsMatchIn(body)
            } else {
                account != null && account.filter(Char::isDigit).endsWith(key)
            }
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
        "(?:ETB|Birr|Br\\.?|ብር)\\s*(\\d[\\d,]*(?:\\.\\d+)?)|(\\d[\\d,]*(?:\\.\\d+)?)\\s*(?:ETB|Birr|ብር)",
        RegexOption.IGNORE_CASE
    )
    // Adverts, announcements and look-alikes: they name a sum but move nothing. Kept in step with
    // _offerRe and _promoRe in lib/core/sms/parser.dart; only used when the message has neither a
    // balance nor a transaction number, which every real alert carries.
    private val offer = Regex(
        "\\boffers?\\b|\\bup to (?:etb|birr|br)|\\bup to [\\d,.]+ ?(?:etb|birr|br)\\b|limit (?:has been |is )?(?:increased|raised|upgraded)|" +
            "\\bdiscount\\b|\\bon (?:purchases|payments|transfers) (?:above|over|of)\\b|\\bper (?:day|week|share)\\b|" +
            "\\bwill be (?:debited|credited|charged|deducted|transferred|paid|withdrawn)\\b|\\babout to (?:send|pay|transfer)\\b|" +
            "is now available|you can (?:now )?(?:get|borrow|receive|apply)|dial \\*[\\d*]+#? (?:to|and)\\b|being processed|" +
            "will be notified|valid (?:until|till)|next time|eligible|borrow|\\b(?:win|wins|winner|won|bonus|lottery|prize|" +
            "promo|promotion|campaign|download|survey|chance|reward|gift|invite|refer)\\b|has requested|requested .{0,20}from you|" +
            "reply (?:1|yes)|waiting for approval|is due|due on|on hold|remind|cancell?ed|rejected|exchange rate|interest rate|" +
            "statement|maintenance|beware|fraud|limit of|reached your|play ?store|app ?store|for more info|onelink\\.to|" +
            "እስከ [\\d,.]+ ?ብር|ያግኙ|ይደውሉ|ይሸለሙ|ቅናሽ|ሽልማት|ስጦታ|ገደብ|ይከፈላል|ያውርዱ|መተግበሪያ|ለበለጠ መረጃ|መበደር|ይበደሩ|" +
            "ተጠቃሚ ይሁኑ|ደረጃዎች|ያድርጉ|ያስተላልፉ|ያስገቡ|ይክፈቱ|ዕድል",
        RegexOption.IGNORE_CASE
    )
    private val txNumber = Regex(
        "transaction (?:number|no\\.?|id)|txn id|\\bref(?:erence)?\\b|\\bFT[A-Z0-9]{8,}|የግብይት ቁጥር", RegexOption.IGNORE_CASE
    )
    private val moneyBack = Regex("revers|refund", RegexOption.IGNORE_CASE)
    private val creditWords = Regex(
        "credited|received|deposited (?:in)?to your|deposited (?:etb |birr )?[\\d,.]+ (?:etb |birr )?to your|has been deposited|refund|reversed|cashback|ተቀብለዋል|ገቢ",
        RegexOption.IGNORE_CASE
    )
    private val debitWords = Regex(
        "debited|\\bdebit\\b|transferr?ed|sent|paid|withdraw|recharged|purchase|bought|deducted|ልከዋል|ከፍለዋል|ተቀንሷል",
        RegexOption.IGNORE_CASE
    )
    // Whole words only: "recharged" is the sum itself, "service charge" is not.
    private val skipBefore = Regex("\\b(?:balance|charges?|vat|fees?|total)\\b", RegexOption.IGNORE_CASE)
    private val balanceFigure = Regex(
        "balance[^\\d]{0,40}?(\\d[\\d,]*(?:\\.\\d+)?)", RegexOption.IGNORE_CASE
    )

    private val feeFigure = Regex(
        "(?:service charge|charge|fee|commission)[^\\d]{0,30}?(\\d[\\d,]*(?:\\.\\d+)?)", RegexOption.IGNORE_CASE
    )
    private val accountRef = Regex(
        "(?:account|acc(?:t)?\\.?|a/c)\\s*(?:no\\.?|number)?\\s*[:#]?\\s*([0-9][0-9*xX]{3,}|[*xX]+[0-9]{2,})",
        RegexOption.IGNORE_CASE
    )
    // A name right after "from"/"to": words that start with a capital, stopping at a bracket,
    // "on", "at", punctuation or a digit.
    private val party = Regex(
        "\\b(from|to)\\s+([A-Z][A-Za-z'.]+(?:\\s+[A-Z][A-Za-z'.]+){0,3})"
    )
    private val notNames = setOf("Your", "You", "Account", "The", "Bank", "ETB", "Birr", "CBE", "Telebirr")

    class Parsed(
        val credit: Boolean, val amount: String, val balance: String?,
        val party: String? = null, val account: String? = null, val fee: String? = null,
        /** What kind of movement, as an index into the alert labels (see [KIND_LABEL]). */
        val kind: Int = if (credit) K_RECEIVED else K_SENT,
        /** The reason the sender typed, when the bank includes one. */
        val reason: String? = null,
    )

    // Label indexes sent by AppState.syncAlerts (13 onwards).
    const val K_RECEIVED = 13; const val K_SENT = 14; const val K_PAID = 15
    const val K_AIRTIME = 16; const val K_CASH = 17; const val K_REFUND = 18
    const val K_LOAN_IN = 20; const val K_LOAN_PAID = 21; const val K_DEPOSIT = 22
    private const val L_FAKE_TITLE = 23; private const val L_FAKE_BODY = 24
    private const val L_REASON = 19; private const val L_BUDGETS = 11; private const val L_OPEN = 8
    private val KIND_FALLBACK = mapOf(
        K_RECEIVED to "Received", K_SENT to "Sent", K_PAID to "Payment",
        K_AIRTIME to "Airtime", K_CASH to "Cash withdrawal", K_REFUND to "Refund",
        K_LOAN_IN to "Loan received", K_LOAN_PAID to "Loan repaid", K_DEPOSIT to "Deposit",
    )
    private val reasonRef = Regex(
        "(?:reason|remark|narration|narrative|purpose|description)\\s*[:\\-]?\\s*([^.\\n;,]{2,40})",
        RegexOption.IGNORE_CASE
    )

    private fun kindOf(body: String, credit: Boolean): Int {
        val b = body.lowercase()
        return when {
            Regex("refund|reversed|reversal|cashback").containsMatchIn(b) -> K_REFUND
            Regex("\\bloan\\b|credit amount|outstanding|repaid|ብድር").containsMatchIn(b) -> if (credit) K_LOAN_IN else K_LOAN_PAID
            credit && b.contains("deposit") -> K_DEPOSIT
            credit -> K_RECEIVED
            Regex("airtime|recharge|ጥቅል|package").containsMatchIn(b) -> K_AIRTIME
            Regex("withdraw|atm|cash out").containsMatchIn(b) -> K_CASH
            Regex("paid|payment|purchase|merchant|bill|ከፍለዋል").containsMatchIn(b) -> K_PAID
            else -> K_SENT
        }
    }

    private fun etb(v: String): String? =
        v.replace(",", "").toDoubleOrNull()?.let { "ETB ${String.format(java.util.Locale.US, "%,.2f", it)}" }

    /** "+ ETB 1,200.00" / "− ETB 400.00"; null when the message is not a transaction. */
    fun summary(body: String): String? = parse(body)?.let { "${if (it.credit) "+" else "−"} ${it.amount}" }

    fun parse(body: String): Parsed? {
        // "Reversal of a failed transaction" is money back, not a failure.
        if (body.length > 2000 || (notice.containsMatchIn(Scam.withoutWarnings(body)) && !moneyBack.containsMatchIn(body))) return null
        val amount = figure.findAll(body).firstOrNull { m ->
            val tail = body.substring(maxOf(0, m.range.first - 30), m.range.first).lowercase()
            !skipBefore.containsMatchIn(tail)
        }?.let { it.groupValues[1].ifEmpty { it.groupValues[2] } } ?: return null
        val c = creditWords.find(body)?.range?.first ?: Int.MAX_VALUE
        val d = debitWords.find(body)?.range?.first ?: Int.MAX_VALUE
        if (c == Int.MAX_VALUE && d == Int.MAX_VALUE) return null
        val value = etb(amount) ?: return null
        val balance = balanceFigure.find(body)?.groupValues?.get(1)?.let(::etb)
        // Adverts, announcements and look-alikes name a sum but move nothing; a real alert carries a
        // transaction number. ("Minimum balance ETB 100" in an advert is not a balance.)
        if (!txNumber.containsMatchIn(body) && offer.containsMatchIn(body)) return null
        if (balance == null && !txNumber.containsMatchIn(body) && Scam.deliversCode(body)) return null
        val credit = c < d
        val who = party.findAll(body).firstOrNull { m ->
            // Money in names the sender ("from"), money out the receiver ("to").
            m.groupValues[1].lowercase() == (if (credit) "from" else "to") &&
                m.groupValues[2].split(' ').first() !in notNames
        }?.groupValues?.get(2)?.trim()
        val acct = accountRef.find(body)?.groupValues?.get(1)?.filter(Char::isDigit)?.takeLast(4)
            ?.takeIf { it.length >= 2 }?.let { "••$it" }
        val fee = feeFigure.find(body)?.groupValues?.get(1)
            ?.takeIf { (it.replace(",", "").toDoubleOrNull() ?: 0.0) > 0 }?.let(::etb)
        val reason = reasonRef.find(body)?.groupValues?.get(1)?.trim()?.takeIf { r ->
            r.none(Char::isDigit) || r.count(Char::isDigit) < 5 // never an account or reference number
        }
        return Parsed(credit, value, balance, who, acct, fee, kindOf(body, credit), reason)
    }

    /** The bank's own logo, round, for the notification's large icon. Bundled with the app. */
    fun logo(context: Context, id: String?): android.graphics.Bitmap? {
        if (id == null) return null
        return try {
            context.assets.open("flutter_assets/assets/providers/$id.webp").use { s ->
                val src = android.graphics.BitmapFactory.decodeStream(s) ?: return null
                val size = 192
                val out = android.graphics.Bitmap.createBitmap(size, size, android.graphics.Bitmap.Config.ARGB_8888)
                val c = android.graphics.Canvas(out)
                val p = android.graphics.Paint(android.graphics.Paint.ANTI_ALIAS_FLAG)
                p.color = 0xFFFFFFFF.toInt()
                c.drawCircle(size / 2f, size / 2f, size / 2f, p)
                // As ProviderBadge draws it: the files already leave room for the circle, and a logo on
                // its own coloured square fills it instead of showing as a square inside.
                p.isFilterBitmap = true
                p.xfermode = android.graphics.PorterDuffXfermode(android.graphics.PorterDuff.Mode.SRC_ATOP)
                c.drawBitmap(src, null, android.graphics.RectF(0f, 0f, size.toFloat(), size.toFloat()), p)
                out
            }
        } catch (_: Exception) { null }
    }

    fun scam(context: Context, cfg: Config, sender: String, kind: Scam.Kind) {
        val fake = kind == Scam.Kind.FAKE_PAYMENT
        val title = label(cfg, if (fake) L_FAKE_TITLE else 6) ?: "Possible scam"
        val advice = label(cfg, if (fake) L_FAKE_BODY else 7)
        if (!NotificationManagerCompat.from(context).areNotificationsEnabled()) return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val nm = context.getSystemService(NotificationManager::class.java)
            nm.createNotificationChannel(
                NotificationChannel(SCAM_CHANNEL, label(cfg, 6) ?: "Scam warnings", NotificationManager.IMPORTANCE_HIGH)
            )
        }
        val n = NotificationCompat.Builder(context, SCAM_CHANNEL)
            .setSmallIcon(R.drawable.ic_stat_kise)
            .setColor(0xFFC93C37.toInt())
            .setContentTitle(title)
            .setContentText(listOfNotNull(sender, advice).joinToString("  ·  "))
            .setStyle(NotificationCompat.BigTextStyle().bigText("$sender\n${advice ?: ""}".trim()))
            .setCategory(NotificationCompat.CATEGORY_MESSAGE)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setAutoCancel(true)
            .build()
        try {
            NotificationManagerCompat.from(context).notify(2000 + (sender.hashCode() and 0xfff), n)
        } catch (_: SecurityException) {}
    }

    fun show(context: Context, cfg: Config, provider: String, body: String, providerId: String? = null) {
        val tx = parse(body) ?: return
        if (dropped(cfg, providerId, body, tx.account)) return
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
        val kind = label(cfg, tx.kind) ?: KIND_FALLBACK[tx.kind]
        fun action(code: Int, action: String) = PendingIntent.getActivity(
            context, code,
            Intent(context, MainActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
                .putExtra(MainActivity.EXTRA_ACTION, action),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )
        val bitmap = logo(context, providerId)
        PopupCard.show(context, cfg, provider, providerId, tx, bitmap)
        val n = NotificationCompat.Builder(context, CHANNEL)
            .setSmallIcon(R.drawable.ic_stat_kise)
            // Green for money in, red for money out: readable at a glance in the shade.
            .setColor(if (tx.credit) 0xFF0E7A5A.toInt() else 0xFFC93C37.toInt())
            .setColorized(false)
            .setLargeIcon(bitmap)
            // The amount is the headline; what it was and who, underneath. Never the balance:
            // the shade is seen by anyone near the phone.
            .setContentTitle(if (cfg.hide) provider else text)
            // Collapsed: "+ ETB 2,500.00" over "Received · Meron Haile · December rent".
            .setContentText(if (cfg.hide) cfg.publicText else listOfNotNull(kind, tx.party ?: provider, tx.reason).joinToString(" · "))
            .setGroup(GROUP)
            .setShowWhen(true)
            .setVisibility(NotificationCompat.VISIBILITY_PRIVATE)
            .setPublicVersion(public)
            .setCategory(NotificationCompat.CATEGORY_STATUS)
            .setAutoCancel(true)
            .setContentIntent(action(1, "activity"))
            .addAction(0, label(cfg, L_OPEN) ?: "Open", action(1, "activity"))
            .addAction(0, label(cfg, L_BUDGETS) ?: "Budgets", action(2, "plan"))
            .apply { if (!cfg.hide) setStyle(details(cfg, provider, tx, text, kind)) }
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

    private fun label(cfg: Config, i: Int) = cfg.labels.getOrNull(i)?.takeIf { it.isNotEmpty() }

    /** Expanded view: every detail the message carries, one per line. */
    private fun details(cfg: Config, provider: String, tx: Parsed, text: String, kind: String?): NotificationCompat.InboxStyle {
        val s = NotificationCompat.InboxStyle().setBigContentTitle("$text  ·  ${kind ?: ""}".trimEnd(' ', '·'))
        tx.party?.let { s.addLine("${label(cfg, if (tx.credit) 0 else 1) ?: ""}  $it".trim()) }
        tx.reason?.let { s.addLine("${label(cfg, L_REASON) ?: "For"}  $it") }
        s.addLine(listOfNotNull(provider, tx.account).joinToString("  "))
        tx.fee?.let { s.addLine("${label(cfg, 3) ?: "Fee"}  $it") }
        return s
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
