package io.github.soloak21.kise

import android.graphics.Color
import android.graphics.Paint
import android.graphics.Typeface
import android.graphics.pdf.PdfDocument
import android.text.TextUtils
import java.io.ByteArrayOutputStream

/**
 * A printable statement as a PDF, drawn with Android's own PdfDocument (no library, nothing leaves
 * the phone). System fonts cover Ethiopic, so Amharic and Tigrinya names print as they are.
 */
object Statement {
    private const val W = 595 // A4 in points.
    private const val H = 842
    private const val M = 36f

    fun render(
        title: String, subtitle: String, summary: List<String>, header: List<String>, rows: List<List<String>>,
        widths: List<Double>, right: List<Boolean>, footer: String,
    ): ByteArray {
        val doc = PdfDocument()
        val ink = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.rgb(20, 20, 20); textSize = 8.5f }
        val bold = Paint(ink).apply { typeface = Typeface.create(Typeface.DEFAULT, Typeface.BOLD) }
        val big = Paint(bold).apply { textSize = 18f; color = Color.rgb(0, 122, 77) }
        val muted = Paint(ink).apply { color = Color.rgb(110, 110, 110) }
        val line = Paint().apply { color = Color.rgb(220, 220, 220); strokeWidth = 0.6f }
        val usable = W - 2 * M
        val total = widths.sum().takeIf { it > 0 } ?: 1.0
        val cols = widths.map { (it / total * usable).toFloat() }
        val rowH = 15f
        var pageNo = 0
        var page: PdfDocument.Page? = null
        var y = 0f

        fun cell(c: android.graphics.Canvas, text: String, x: Float, w: Float, base: Float, p: Paint, alignRight: Boolean) {
            val t = TextUtils.ellipsize(text, android.text.TextPaint(p), w - 6f, TextUtils.TruncateAt.END).toString()
            val tx = if (alignRight) x + w - 3f - p.measureText(t) else x + 3f
            c.drawText(t, tx, base, p)
        }

        fun finishPage() {
            val p = page ?: return
            val c = p.canvas
            c.drawText(footer, M, H - 20f, muted)
            val n = "$pageNo"
            c.drawText(n, W - M - muted.measureText(n), H - 20f, muted)
            doc.finishPage(p)
        }

        fun newPage() {
            finishPage()
            pageNo++
            page = doc.startPage(PdfDocument.PageInfo.Builder(W, H, pageNo).create())
            val c = page!!.canvas
            y = M
            if (pageNo == 1) {
                y += 18f
                c.drawText(title, M, y, big)
                y += 16f
                c.drawText(subtitle, M, y, muted)
                y += 8f
                for (s in summary) {
                    y += 14f
                    c.drawText(s, M, y, ink)
                }
                y += 18f
            }
            var x = M
            for (i in header.indices) {
                cell(c, header[i], x, cols[i], y, bold, right.getOrElse(i) { false })
                x += cols[i]
            }
            y += 5f
            c.drawLine(M, y, W - M, y, line)
            y += rowH - 4f
        }

        newPage()
        for (r in rows) {
            if (y > H - 48f) newPage()
            val c = page!!.canvas
            var x = M
            for (i in r.indices.take(cols.size)) {
                cell(c, r[i], x, cols[i], y, ink, right.getOrElse(i) { false })
                x += cols[i]
            }
            c.drawLine(M, y + 4f, W - M, y + 4f, line)
            y += rowH
        }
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
