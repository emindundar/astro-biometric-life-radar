package app.pilo.ay

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.IOException

class Keep(private val activity: Activity) {
    private var bytes: ByteArray? = null
    private var answer: MethodChannel.Result? = null

    fun ask(call: MethodCall, result: MethodChannel.Result) {
        if (answer != null) return result.error("busy", null, null)
        bytes = call.argument<ByteArray>("bytes")
        answer = result
        try {
            activity.startActivityForResult(
                Intent(Intent.ACTION_CREATE_DOCUMENT)
                    .addCategory(Intent.CATEGORY_OPENABLE)
                    .setType("application/json")
                    .putExtra(Intent.EXTRA_TITLE, call.argument<String>("name")),
                CODE,
            )
        } catch (_: ActivityNotFoundException) {
            finish { it.error("no-files", null, null) }
        }
    }

    fun answered(code: Int, resultCode: Int, data: Intent?) {
        if (code != CODE) return
        val place = data?.data
        val content = bytes
        if (resultCode != Activity.RESULT_OK || place == null || content == null) {
            return finish { it.success(false) }
        }
        try {
            val stream = activity.contentResolver.openOutputStream(place, "wt")
                ?: throw IOException()
            stream.use { it.write(content) }
            finish { it.success(true) }
        } catch (_: IOException) {
            finish { it.error("not-written", null, null) }
        } catch (_: SecurityException) {
            finish { it.error("not-written", null, null) }
        }
    }

    private fun finish(tell: (MethodChannel.Result) -> Unit) {
        val waiting = answer
        answer = null
        bytes = null
        if (waiting != null) tell(waiting)
    }

    private companion object {
        const val CODE = 4107
    }
}
