package app.pilo.ay

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val compass by lazy { Compass(this) }
    private val where by lazy { Where(this) }
    private val keep by lazy { Keep(this) }
    private val sleep by lazy { Sleep(this) }
    private val voice by lazy { Voice(this) }
    private var shake: Shake? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "astro/widget")
            .setMethodCallHandler { call, result ->
                if (call.method == "show") {
                    PiloWidget.show(this, call.arguments<Map<String, String>>())
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, "astro/compass")
            .setStreamHandler(compass)
        val shaken = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "astro/shake")
        shake = Shake(this) { shaken.invokeMethod("shook", null) }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "astro/where")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "once" -> where.ask(result)
                    "quiet" -> where.askQuietly(result)
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "astro/sleep")
            .setMethodCallHandler(sleep::answer)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "astro/voice")
            .setMethodCallHandler(voice::answer)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "astro/keep")
            .setMethodCallHandler { call, result ->
                if (call.method == "file") keep.ask(call, result) else result.notImplemented()
            }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        where.answered(requestCode, grantResults)
        sleep.answered(requestCode, grantResults)
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        keep.answered(requestCode, resultCode, data)
    }

    override fun onPause() {
        compass.pause()
        shake?.pause()
        super.onPause()
    }

    override fun onResume() {
        super.onResume()
        compass.resume()
        shake?.resume()
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        compass.onCancel(null)
        shake?.pause()
        where.close()
        sleep.close()
        voice.close()
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
