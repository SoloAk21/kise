package io.github.soloak21.kise

/**
 * Fraud patterns seen in Ethiopia: fake bank and telebirr messages, prize scams, PIN and code requests.
 * Plain Kotlin with no Android in it. Looks at one message as it arrives and keeps nothing.
 */
object Scam {
    enum class Kind {
        /** Asks for a secret, or pushes a link with a prize or a threat. */
        TRICK,

        /** Worded like a bank's payment alert, but sent from a person's phone number. */
        FAKE_PAYMENT,
    }

    private val I = RegexOption.IGNORE_CASE
    private val link = Regex("(?:https?://|www\\.)([^\\s/,:?]+)|\\b((?:bit\\.ly|t\\.me|tinyurl\\.com|[a-z0-9-]+\\.(?:com|net|xyz|top|link|info|online|site|shop|click)))\\b", I)
    private val money = Regex("bank|telebirr|cbe|birr|\\betb\\b|account|wallet|ብር|ባንክ|ሂሳብ|ሒሳብ|ቴሌብር", I)
    private const val SECRET = "(?:\\bpin\\b|\\botp\\b|password|passcode|\\bcode\\b|ፒን|ኮድ|ሚስጥር|ምስጢር|የይለፍ ቃል)"
    // "Send us your PIN", "ኮዱን ይላኩ": a request, not a code being delivered.
    private val asks = Regex(
        "\\b(?:send|reply|share|give|tell|provide|submit|forward|confirm|enter|text)\\b[^.\\n]{0,40}$SECRET|" +
            "$SECRET[^.\\n]{0,30}(?:ይላኩ|ላክ|ይንገሩ|ንገረ|ያስገቡ|ይስጡ)", I
    )
    // Sentences that warn people ("never share your PIN") are the opposite of a scam.
    private val warning = Regex("never|do not|don.t|not share|will not ask|አይስጡ|አያጋሩ|አይንገሩ|አይጠይቅ|አይላኩ|ለማንም", I)
    private val sentence = Regex("[^.\\n።]+[.።]?")
    private val prize = Regex(
        "congratulat|you (?:have )?won|winner|lottery|prize|reward|bonus|free gift|ሽልማት|አሸናፊ|እንኳን ደስ", I
    )
    private val threat = Regex("blocked|suspend|locked|expired?\\b|deactivat|ታግዷል|ይታገዳል|ይዘጋል", I)
    private val urgent = Regex("verify|update your|አረጋግጡ|ያረጋግጡ", I)
    // Bank sites (as in lib/core/sms/official_links.dart) and app stores.
    private val known = listOf(
        "cbe.com.et", "cbe.et", "combanketh.et", "ethiotelecom.et", "awashbank.com", "bankofabyssinia.com",
        "dashensuperapp.com", "dashenbanksc.com", "play.google.com", "apps.apple.com",
    )
    private val person = Regex("^(?:\\+?251|0)?[79]\\d{8}$")
    private val moved = Regex(
        "\\b(?:you have (?:received|sent|transferred)|has been (?:credited|debited|deposited)|(?:was|is) (?:credited|debited)|credited with|debited with)\\b|ተቀብለዋል|ገቢ ተደርጓል|ገቢ ሆኗል", I
    )
    private val figure = Regex("(?:etb|birr|br\\.?|ብር)\\s*\\d|\\d\\s*(?:etb|birr|ብር)", I)
    private val proof = Regex("balance|transaction (?:number|no|id)|txn|\\bref|\\bFT[A-Z0-9]{8,}|ቀሪ ሂሳብ|ቀሪ ሒሳብ|የግብይት ቁጥር", I)

    /** [body] without the sentences that tell people to keep their PIN to themselves. */
    fun withoutWarnings(body: String): String =
        if (!warning.containsMatchIn(body)) body
        else sentence.replace(body) { if (warning.containsMatchIn(it.value)) "" else it.value }

    // A code being delivered: "OTP 884213 for payment of…", "123456 is your PIN" (as in secret_codes.dart).
    private val delivers = Regex(
        "(?:\\botp\\b|password|passcode|\\bpin\\b|(?:verification|activation|confirmation|security|secret) code|የማረጋገጫ ኮድ|ሚስጥር ቁጥር|ፒን)" +
            "(?:(?!\\.\\s|\\n|\\bcall\\b|\\bdial\\b|\\bcontact\\b|\\bnever\\b).){0,90}?(?<![\\d.,*xX/])\\d{4,8}(?![\\d*/]|[.,]\\d)|" +
            "(?<![\\d.,*xX/])\\d{4,8} is your .{0,40}(?:otp|password|passcode|pin|code)", I
    )

    /** True for a message whose point is a one-time code; Kise shows nothing for those. */
    fun deliversCode(body: String) = delivers.containsMatchIn(body)

    private fun unknownLink(body: String) = link.findAll(body).any { m ->
        val host = m.groupValues[1].ifEmpty { m.groupValues[2] }.lowercase().trimEnd('.')
        known.none { host == it || host.endsWith(".$it") }
    }

    /**
     * What is wrong with [body] from [sender], or null. [bank]: the sender name is a bank's. Sender names
     * can be faked, so those are checked too, but only for what a bank never does: a threat or a request
     * for a secret together with a link that isn't the bank's.
     */
    fun check(sender: String, body: String, bank: Boolean): Kind? {
        if (body.length > 2000) return null
        val text = withoutWarnings(body)
        val secret = asks.containsMatchIn(text)
        val stranger = unknownLink(text)
        if (bank) return if (stranger && (secret || threat.containsMatchIn(text))) Kind.TRICK else null
        val aboutMoney = money.containsMatchIn(text)
        val prized = prize.containsMatchIn(text)
        if ((aboutMoney && secret) || (stranger && prized) ||
            (aboutMoney && stranger && (threat.containsMatchIn(text) || urgent.containsMatchIn(text)))
        ) return Kind.TRICK
        val number = sender.filter { it.isDigit() || it == '+' }
        if (person.matches(number) && moved.containsMatchIn(text) && figure.containsMatchIn(text) &&
            proof.containsMatchIn(text)
        ) return Kind.FAKE_PAYMENT
        return null
    }
}
