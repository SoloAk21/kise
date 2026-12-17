package io.github.soloak21.kise

import android.graphics.Canvas
import android.graphics.Color
import android.graphics.LinearGradient
import android.graphics.Paint
import android.graphics.Path
import android.graphics.RectF
import android.graphics.Shader
import android.graphics.Typeface
import android.graphics.pdf.PdfDocument
import android.text.TextUtils
import java.io.ByteArrayOutputStream

/**
 * A printable statement as a PDF, drawn with Android's own PdfDocument (no library, nothing leaves
 * the phone). System fonts cover Ethiopic, so Amharic and Tigrinya names print as they are.
 *
 * Layout: a brand-green band with the Kise mark, the title and who it is for; summary cards
 * (money in, money out, fees, net); then a table whose header repeats on every page, with striped
 * rows, money in in green and money out in red; "Page x of y" and the footer on every page.
 */
object Statement {
    private const val W = 595 // A4 in points.
    private const val H = 842
    private const val M = 36f
    private val GREEN = Color.rgb(14, 122, 90)
    private val DEEP = Color.rgb(11, 59, 44)
    private val RED = Color.rgb(198, 46, 54)
    private val INK = Color.rgb(16, 24, 20)
    private val MUTED = Color.rgb(102, 112, 107)
    private val LINE = Color.rgb(227, 232, 229)
    private val STRIPE = Color.rgb(244, 248, 246)
    private val TINT = Color.rgb(231, 243, 238)

    /** The Kise mark: the pocket shape from the launcher icon, in a 108-unit box. */
    private fun mark(c: Canvas, cx: Float, cy: Float, size: Float, bg: Int, fg: Int) {
        val r = size / 2
        c.drawCircle(cx, cy, r, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = bg })
        val k = size / 72f // The pocket spans 36..72 of 108: scale it to sit inside the circle.
        val ox = cx - 54f * k
        val oy = cy - 58f * k
        fun X(v: Float) = ox + v * k
        fun Y(v: Float) = oy + v * k
        val path = Path().apply {
            moveTo(X(36f), Y(38f)); lineTo(X(72f), Y(38f)); lineTo(X(72f), Y(60f))
            cubicTo(X(72f), Y(69f), X(63f), Y(75f), X(54f), Y(79f))
            cubicTo(X(45f), Y(75f), X(36f), Y(69f), X(36f), Y(60f)); close()
        }
        c.drawPath(path, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = fg })
        c.drawLine(X(40f), Y(47f), X(68f), Y(47f), Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = bg; strokeWidth = 2.5f * k; strokeCap = Paint.Cap.ROUND
        })
    }

    fun render(
        title: String, subtitle: String, summary: List<String>, header: List<String>, rows: List<List<String>>,
        widths: List<Double>, right: List<Boolean>, footer: String, tones: List<String> = emptyList(),
        owner: String = "",
    ): ByteArray {
        val doc = PdfDocument()
        val ink = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = INK; textSize = 8.3f }
        val bold = Paint(ink).apply { typeface = Typeface.create(Typeface.DEFAULT, Typeface.BOLD) }
        val headText = Paint(bold).apply { color = Color.WHITE; textSize = 7.2f; letterSpacing = 0.04f }
        val muted = Paint(ink).apply { color = MUTED; textSize = 7.5f }
        val inPaint = Paint(bold).apply { color = GREEN }
        val outPaint = Paint(ink).apply { color = RED }
        val line = Paint().apply { color = LINE; strokeWidth = 0.5f }
        val fill = Paint().apply { style = Paint.Style.FILL }
        val usable = W - 2 * M
        val total = widths.sum().takeIf { it > 0 } ?: 1.0
        val cols = widths.map { (it / total * usable).toFloat() }
        val rowH = 16f
        val bandH = 92f
        val cardsH = if (summary.isEmpty()) 0f else 58f
        val firstTop = M + bandH + 14f + cardsH + 18f
        val tableTop = M + 30f
        val bottom = H - 52f
        // Pages needed, so every footer can say "Page x of y".
        val firstRows = ((bottom - firstTop - 20f) / rowH).toInt().coerceAtLeast(1)
        val otherRows = ((bottom - tableTop - 20f) / rowH).toInt().coerceAtLeast(1)
        val pages = if (rows.size <= firstRows) 1 else 1 + (rows.size - firstRows + otherRows - 1) / otherRows
        var pageNo = 0
        var page: PdfDocument.Page? = null
        var y = 0f

        fun cell(c: Canvas, text: String, x: Float, w: Float, base: Float, p: Paint, alignRight: Boolean) {
            val t = TextUtils.ellipsize(text, android.text.TextPaint(p), w - 8f, TextUtils.TruncateAt.END).toString()
            val tx = if (alignRight) x + w - 4f - p.measureText(t) else x + 4f
            c.drawText(t, tx, base, p)
        }

        fun finishPage() {
            val p = page ?: return
            val c = p.canvas
            c.drawLine(M, H - 38f, W - M, H - 38f, line)
            mark(c, M + 6f, H - 25f, 12f, GREEN, Color.WHITE)
            c.drawText(TextUtils.ellipsize(footer, android.text.TextPaint(muted), usable - 110f, TextUtils.TruncateAt.END).toString(),
                M + 18f, H - 22f, muted)
            val n = "$pageNo / $pages"
            c.drawText(n, W - M - muted.measureText(n), H - 22f, muted)
            doc.finishPage(p)
        }

        fun tableHeader(c: Canvas) {
            fill.color = DEEP
            c.drawRoundRect(RectF(M, y, W - M, y + 20f), 4f, 4f, fill)
            var x = M
            for (i in header.indices) {
                cell(c, header[i].uppercase(), x, cols[i], y + 13.5f, headText, right.getOrElse(i) { false })
                x += cols[i]
            }
            y += 20f + 12f
        }

        fun newPage() {
            finishPage()
            pageNo++
            page = doc.startPage(PdfDocument.PageInfo.Builder(W, H, pageNo).create())
            val c = page!!.canvas
            if (pageNo == 1) {
                // Brand band.
                fill.shader = LinearGradient(M, M, W - M, M + bandH, GREEN, DEEP, Shader.TileMode.CLAMP)
                c.drawRoundRect(RectF(M, M, W - M, M + bandH), 12f, 12f, fill)
                fill.shader = null
                mark(c, M + 34f, M + bandH / 2, 40f, Color.WHITE, GREEN)
                val white = Paint(bold).apply { color = Color.WHITE; textSize = 20f }
                val whiteSmall = Paint(ink).apply { color = Color.argb(220, 255, 255, 255); textSize = 8.5f }
                c.drawText(TextUtils.ellipsize(title, android.text.TextPaint(white), usable - 90f, TextUtils.TruncateAt.END).toString(),
                    M + 66f, M + 44f, white)
                val who = listOf(owner, subtitle).filter { it.isNotBlank() }.joinToString("  ·  ")
                c.drawText(TextUtils.ellipsize(who, android.text.TextPaint(whiteSmall), usable - 90f, TextUtils.TruncateAt.END).toString(),
                    M + 66f, M + 64f, whiteSmall)
                y = M + bandH + 14f
                // Summary cards: "Label\tValue".
                if (summary.isNotEmpty()) {
                    val gap = 8f
                    val cw = (usable - gap * (summary.size - 1)) / summary.size
                    for ((i, s) in summary.withIndex()) {
                        val parts = s.split('\t')
                        val label = parts.getOrElse(0) { "" }
                        val value = parts.getOrElse(1) { "" }
                        val x = M + i * (cw + gap)
                        fill.color = TINT
                        c.drawRoundRect(RectF(x, y, x + cw, y + cardsH), 8f, 8f, fill)
                        c.drawText(label.uppercase(), x + 10f, y + 18f, Paint(muted).apply { letterSpacing = 0.05f })
                        val tone = when (i) { 0 -> GREEN; 1, 2 -> RED; else -> INK }
                        val vp = Paint(bold).apply { color = tone; textSize = 13f }
                        c.drawText(TextUtils.ellipsize(value, android.text.TextPaint(vp), cw - 20f, TextUtils.TruncateAt.END).toString(),
                            x + 10f, y + 40f, vp)
                    }
                    y += cardsH
                }
                y += 18f
            } else {
                mark(c, M + 8f, M + 6f, 16f, GREEN, Color.WHITE)
                c.drawText(TextUtils.ellipsize(title, android.text.TextPaint(bold), usable - 30f, TextUtils.TruncateAt.END).toString(),
                    M + 22f, M + 9f, bold)
                y = tableTop
            }
            tableHeader(c)
        }

        newPage()
        for ((ri, r) in rows.withIndex()) {
            if (y > bottom) newPage()
            val c = page!!.canvas
            if (ri % 2 == 1) {
                fill.color = STRIPE
                c.drawRect(M, y - 11f, W - M, y + 5f, fill)
            }
            var x = M
            for (i in r.indices.take(cols.size)) {
                val p = when (tones.getOrElse(i) { "" }) {
                    "in" -> inPaint
                    "out" -> outPaint
                    "muted" -> muted
                    else -> ink
                }
                cell(c, r[i], x, cols[i], y, p, right.getOrElse(i) { false })
                x += cols[i]
            }
            y += rowH
        }
        if (rows.isEmpty()) page!!.canvas.drawText("—", M + 4f, y, muted)
        finishPage()
        val out = ByteArrayOutputStream()
        doc.writeTo(out)
        doc.close()
        return out.toByteArray()
    }
}

/**
 * The text of a PDF statement a bank gave the user, read by Android itself (PdfRenderer text
 * extraction: Android 15+, or Android 11-14 with the PDF module update). No library and no
 * network; the copy written to the cache for reading is deleted at once.
 */
object PdfText {
    /** "lines" with the text lines, or "error": "password", "unsupported" or "unreadable". */
    fun read(context: android.content.Context, bytes: ByteArray, password: String?): Map<String, Any> {
        val sdk = android.os.Build.VERSION.SDK_INT
        val preV = sdk in 30..34 &&
            android.os.ext.SdkExtensions.getExtensionVersion(android.os.Build.VERSION_CODES.S) >= 13
        if (sdk < 35 && !preV) return mapOf("error" to "unsupported")
        val file = java.io.File(context.cacheDir, "statement-import.pdf")
        return try {
            file.writeBytes(bytes)
            android.os.ParcelFileDescriptor.open(file, android.os.ParcelFileDescriptor.MODE_READ_ONLY).use { fd ->
                mapOf("lines" to (if (sdk >= 35) readV(fd, password) else readPreV(fd, password)))
            }
        } catch (_: SecurityException) {
            mapOf("error" to "password") // Locked with a password, or the wrong one was typed.
        } catch (_: Exception) {
            mapOf("error" to "unreadable")
        } finally {
            file.delete()
        }
    }

    private fun params(password: String?) =
        android.graphics.pdf.LoadParams.Builder().apply { if (!password.isNullOrEmpty()) setPassword(password) }.build()

    @android.annotation.SuppressLint("NewApi")
    private fun readV(fd: android.os.ParcelFileDescriptor, password: String?): List<String> {
        val out = ArrayList<String>()
        android.graphics.pdf.PdfRenderer(fd, params(password)).use { r ->
            for (i in 0 until minOf(r.pageCount, 300)) {
                r.openPage(i).use { page -> page.textContents.forEach { out.addAll(it.text.split('\n')) } }
            }
        }
        return out
    }

    @android.annotation.SuppressLint("NewApi")
    private fun readPreV(fd: android.os.ParcelFileDescriptor, password: String?): List<String> {
        val out = ArrayList<String>()
        android.graphics.pdf.PdfRendererPreV(fd, params(password)).use { r ->
            for (i in 0 until minOf(r.pageCount, 300)) {
                r.openPage(i).use { page -> page.textContents.forEach { out.addAll(it.text.split('\n')) } }
            }
        }
        return out
    }
}
