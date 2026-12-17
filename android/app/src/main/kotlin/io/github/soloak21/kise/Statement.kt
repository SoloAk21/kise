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
