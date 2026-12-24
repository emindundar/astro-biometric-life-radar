package app.pilo.ay

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.LinearGradient
import android.graphics.Paint
import android.graphics.Path
import android.graphics.RadialGradient
import android.graphics.RectF
import android.graphics.Shader
import android.graphics.Typeface
import android.os.Build
import android.text.Layout
import android.text.StaticLayout
import android.text.TextPaint
import android.text.TextUtils
import java.util.Calendar
import kotlin.math.PI
import kotlin.math.cos
import kotlin.math.min
import kotlin.math.sin

class Card(
    val title: String,
    val text: String,
    val moon: String,
    val sky: List<Double>,
    val energy: String?,
    val falls: String?,
)

class Look(val top: Long, val bottom: Long, val hill: Long, val text: Long, val shines: Boolean)

enum class Hour(private val light: Look, private val dark: Look) {
    MORNING(
        Look(0xFFFFC9A8, 0xFFFFEBC9, 0xFFF3A18C, 0xFF2B2140, false),
        Look(0xFF3A2A55, 0xFFA85F68, 0xFF2E2145, 0xFFFFF9EC, true),
    ),
    DAY(
        Look(0xFF8CCBF7, 0xFFDDF2FF, 0xFF8FCBB0, 0xFF2B2140, false),
        Look(0xFF16315E, 0xFF3F76A8, 0xFF14294A, 0xFFFFF9EC, true),
    ),
    EVENING(evening, evening),
    NIGHT(night, night);

    fun look(isDark: Boolean) = if (isDark) dark else light

    companion object {
        val begins = listOf(5, 11, 17, 21)

        fun now() = when (Calendar.getInstance().get(Calendar.HOUR_OF_DAY)) {
            in 5..10 -> MORNING
            in 11..16 -> DAY
            in 17..20 -> EVENING
            else -> NIGHT
        }
    }
}

private val evening = Look(0xFF33276E, 0xFFD9768A, 0xFF2A1F57, 0xFFFFF9EC, true)
private val night = Look(0xFF0F1538, 0xFF3D3585, 0xFF1B1846, 0xFFFFF9EC, true)

private val planets = listOf(
    0xFFF6E7B4, 0xFFFFB627, 0xFF7CC6FE, 0xFFFF9EBB, 0xFFFF6B4A, 0xFFE0A875, 0xFFB9A7E8,
)
private val dust = listOf(
    Triple(0.62f, 0.17f, 0.8f), Triple(0.70f, 0.07f, 1.3f), Triple(0.79f, 0.20f, 0.9f), Triple(0.86f, 0.09f, 1f),
    Triple(0.94f, 0.22f, 1.2f), Triple(0.96f, 0.44f, 0.8f), Triple(0.58f, 0.36f, 0.7f), Triple(0.90f, 0.34f, 0.7f),
    Triple(0.06f, 0.74f, 0.9f), Triple(0.20f, 0.66f, 0.7f),
)

class Scenery(private val context: Context, private val card: Card, width: Int, height: Int, isDark: Boolean) {
    private val density = min(context.resources.displayMetrics.density, 900f / maxOf(width, height))
    private val w = width * density
    private val h = height * density
    private val isWide = width > height * 1.5
    private val unit = min(w / (if (isWide) 338f else 158f), h / 158f)
    private val hour = Hour.now()
    private val look = hour.look(isDark)
    private val bitmap = Bitmap.createBitmap(w.toInt(), h.toInt(), Bitmap.Config.ARGB_8888)
    private val canvas = Canvas(bitmap)
    private val heartX = w * (if (isWide) 0.8f else 0.72f)
    private val heartY = h * (if (isWide) 0.56f else 0.72f)

    fun draw(): Bitmap {
        val corner = if (Build.VERSION.SDK_INT >= 31) {
            context.resources.getDimension(android.R.dimen.system_app_widget_background_radius) /
                context.resources.displayMetrics.density * density
        } else {
            22 * density
        }
        canvas.clipPath(Path().apply { addRoundRect(RectF(0f, 0f, w, h), corner, corner, Path.Direction.CW) })
        sky()
        rings()
        canvas.drawOval(RectF(-w * 0.35f, h * 0.83f, w * 1.55f, h * 1.73f), fill(if (card.falls == "snow") 0xFFFFFFFF else look.hill))
        card.falls?.let(::fall)
        pilo()
        words()
        return bitmap
    }

    private fun fill(color: Long) = Paint(Paint.ANTI_ALIAS_FLAG).apply { this.color = color.toInt() }

    private fun sky() {
        canvas.drawPaint(Paint().apply {
            shader = LinearGradient(0f, 0f, w * 0.35f, h, look.top.toInt(), look.bottom.toInt(), Shader.TileMode.CLAMP)
        })
        if (look.shines && card.falls == null) {
            dust.forEach { (x, y, r) -> canvas.drawCircle(x * w, y * h, r * unit, fill(0xBFFFFFFF)) }
        }
        val glow = Color.argb(if (look.shines) 140 else 204, 0xFF, 0xE9, 0xA8)
        canvas.drawPaint(Paint().apply {
            shader = RadialGradient(
                heartX, heartY, h * 0.55f, glow, Color.argb(0, 0xFF, 0xE9, 0xA8), Shader.TileMode.CLAMP,
            )
        })
    }

    private fun fall(kind: String) {
        val snows = kind == "snow"
        val paint = fill(if (snows) 0xD9FFFFFF else if (look.shines) 0x73FFFFFF else 0x733F7FBF).apply {
            strokeWidth = 1.3f * unit
            strokeCap = Paint.Cap.ROUND
        }
        repeat(if (isWide) 44 else 22) { drop ->
            val x = drop * 61 % 97 / 97f * w
            val y = drop * 37 % 89 / 89f * h
            val onWords = if (isWide) x < w * 0.6f else y < h * 0.6f && x < w * 0.88f
            if (snows) {
                if (!onWords) canvas.drawCircle(x, y, (1.2f + drop % 3 * 0.6f) * unit, paint)
            } else {
                val long = (7 + drop % 3 * 2) * unit
                paint.alpha = if (onWords) 0x29 else 0x73
                canvas.drawLine(x, y, x - long * 0.25f, y + long, paint)
            }
        }
    }

    private fun rings() {
        val line = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE
            strokeWidth = 0.8f * unit
            color = Color.argb(if (look.shines) 51 else 128, 255, 255, 255)
        }
        repeat(if (isWide) 7 else 3) { ring ->
            val r = if (isWide) min(h, w * 0.45f) * (0.34f + ring * 0.045f) else h * (0.42f + ring * 0.13f)
            canvas.drawCircle(heartX, heartY, r, line)
            val place = card.sky.getOrNull(ring)
            if (isWide && place != null) {
                val angle = -place * PI / 180
                val x = heartX + r * cos(angle).toFloat()
                val y = heartY + r * sin(angle).toFloat()
                val size = (if (ring < 2) 5f else 3.6f) * unit
                canvas.drawCircle(x, y, size, Paint(Paint.ANTI_ALIAS_FLAG).apply {
                    shader = RadialGradient(
                        x - size * 0.4f, y - size * 0.4f, size * 1.3f, Color.WHITE, planets[ring].toInt(),
                        Shader.TileMode.CLAMP,
                    )
                })
            }
        }
    }

    private fun pilo() {
        val asleep = hour == Hour.NIGHT
        val opens = !asleep && (card.falls == "rain" || card.falls == "snow")
        val picture = BitmapFactory.decodeResource(
            context.resources,
            when {
                asleep -> R.drawable.pilo_sleep
                opens -> R.drawable.pilo_umbrella
                card.energy == "low" -> R.drawable.pilo_low
                card.energy == "mid" -> R.drawable.pilo_mid
                card.energy == "high" -> R.drawable.pilo_high
                else -> R.drawable.pilo_hello
            },
        )
        val wide = (if (isWide) 113f else 98f) * unit * (if (asleep) 0.74f else if (opens) 0.94f else 1f)
        val tall = wide * picture.height / picture.width
        val x = w * (if (isWide) 0.8f else if (opens) 0.7f else 0.73f)
        val y = h * (if (isWide) 0.62f else 0.74f)
        canvas.drawBitmap(
            picture, null, RectF(x - wide / 2, y - tall / 2, x + wide / 2, y + tall / 2),
            Paint(Paint.FILTER_BITMAP_FLAG or Paint.ANTI_ALIAS_FLAG),
        )
    }

    private fun words() {
        val left = 15 * unit
        val room = if (isWide) w * 0.5f else w - 28 * unit
        var y = 13 * unit
        val moon = text(card.moon, "Nunito-Bold", 12f, room, 1, 1f, Float.MAX_VALUE)
        y = place(moon, left, y) + 1 * unit
        val title = text(card.title, "Baloo2-ExtraBold", if (isWide) 21f else 18f, room, if (isWide) 2 else 3, 0.68f, h * 0.45f)
        y = place(title, left, y) + 4 * unit
        if (isWide) place(text(card.text, "Nunito-Bold", 13.5f, room, 5, 1f, h - y - 12 * unit), left, y)
    }

    private fun place(layout: StaticLayout, x: Float, y: Float): Float {
        canvas.save()
        canvas.translate(x, y)
        layout.draw(canvas)
        canvas.restore()
        return y + layout.height
    }

    private fun text(
        words: String, font: String, size: Float, room: Float, lines: Int, spacing: Float, tallest: Float,
    ): StaticLayout {
        val paint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
            color = look.text.toInt()
            typeface = Typeface.createFromAsset(context.assets, "flutter_assets/assets/fonts/$font.ttf")
        }
        var scale = 1f
        while (true) {
            paint.textSize = size * scale * unit
            val layout = StaticLayout.Builder.obtain(words, 0, words.length, paint, room.toInt())
                .setAlignment(Layout.Alignment.ALIGN_NORMAL)
                .setLineSpacing(0f, spacing)
                .setIncludePad(false)
                .setMaxLines(if (scale > 0.72f) Int.MAX_VALUE else lines)
                .setEllipsize(TextUtils.TruncateAt.END)
                .build()
            val widest = words.split(" ").maxOf { paint.measureText(it) }
            if (scale <= 0.72f || layout.lineCount <= lines && layout.height <= tallest && widest <= room) return layout
            scale -= 0.05f
        }
    }
}
