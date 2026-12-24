package app.pilo.ay

import android.content.Context
import android.media.AudioAttributes
import android.media.SoundPool
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.IOException

class Voice(private val context: Context) {
    private val pool = SoundPool.Builder()
        .setMaxStreams(4)
        .setAudioAttributes(
            AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build(),
        )
        .build()
        .apply { setOnLoadCompleteListener { _, id, status -> if (status == 0) play(id) } }
    private val loaded = mutableMapOf<String, Int>()

    fun answer(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != "play") return result.notImplemented()
        val name = call.arguments<String>()!!
        val id = loaded[name]
        if (id != null) {
            play(id)
        } else {
            try {
                context.assets.openFd("flutter_assets/assets/sounds/$name.wav").use {
                    loaded[name] = pool.load(it, 1)
                }
            } catch (_: IOException) {
                return result.error("no-sound", null, null)
            }
        }
        result.success(null)
    }

    fun close() = pool.release()

    private fun play(id: Int) {
        pool.play(id, 1f, 1f, 1, 0, 1f)
    }
}
