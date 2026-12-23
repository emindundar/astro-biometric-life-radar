package app.pilo.ay

import android.app.Activity
import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.view.Surface
import android.view.WindowManager
import io.flutter.plugin.common.EventChannel

/** How the phone is held: the way up and the magnet, both seen from the screen. */
class Compass(private val activity: Activity) : EventChannel.StreamHandler, SensorEventListener {
    private val sensors = activity.getSystemService(Context.SENSOR_SERVICE) as SensorManager
    private val gravity = sensors.getDefaultSensor(Sensor.TYPE_GRAVITY)
        ?: sensors.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)
    private val magnet = sensors.getDefaultSensor(Sensor.TYPE_MAGNETIC_FIELD)
    private var sink: EventChannel.EventSink? = null
    private var up: List<Double>? = null

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        if (gravity == null || magnet == null) {
            events.error("no-compass", null, null)
            return
        }
        sink = events
        resume()
        // Nobody touches the screen while holding it up.
        activity.window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
    }

    override fun onCancel(arguments: Any?) {
        pause()
        sink = null
        activity.window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
    }

    /** Android does not stop sensors by itself when the app is left. */
    fun pause() {
        sensors.unregisterListener(this)
        up = null
    }

    fun resume() {
        if (sink == null) return
        sensors.unregisterListener(this)
        sensors.registerListener(this, gravity, SensorManager.SENSOR_DELAY_GAME)
        sensors.registerListener(this, magnet, SensorManager.SENSOR_DELAY_GAME)
    }

    override fun onSensorChanged(event: SensorEvent) {
        // At rest this sensor points up, not down.
        if (event.sensor.type != Sensor.TYPE_MAGNETIC_FIELD) {
            up = onScreen(event.values)
            return
        }
        val now = up ?: return
        // 0: not to be trusted, 1: poor, 2: good.
        val trust = event.accuracy.coerceIn(0, 2).toDouble()
        sink?.success(now + onScreen(event.values) + trust)
    }

    /** Sensors know the device; tablets may show the app turned on it. */
    @Suppress("DEPRECATION")
    private fun onScreen(v: FloatArray): List<Double> {
        val (x, y) = when (activity.windowManager.defaultDisplay.rotation) {
            Surface.ROTATION_90 -> v[1] to -v[0]
            Surface.ROTATION_180 -> -v[0] to -v[1]
            Surface.ROTATION_270 -> -v[1] to v[0]
            else -> v[0] to v[1]
        }
        return listOf(x.toDouble(), y.toDouble(), v[2].toDouble())
    }

    override fun onAccuracyChanged(sensor: Sensor, accuracy: Int) = Unit
}
