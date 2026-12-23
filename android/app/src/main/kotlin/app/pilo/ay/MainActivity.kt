package app.pilo.ay

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val compass by lazy { Compass(this) }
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
    }

    override fun onPause() {
        compass.pause()
        super.onPause()
    }

    override fun onResume() {
        super.onResume()
        compass.resume()
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        compass.onCancel(null)
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
