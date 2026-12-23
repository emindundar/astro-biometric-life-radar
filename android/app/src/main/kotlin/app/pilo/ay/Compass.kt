package app.pilo.ay

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import io.flutter.plugin.common.EventChannel

/** How the phone is held: the way up and the magnet, both seen from the phone. */
class Compass(context: Context) : EventChannel.StreamHandler, SensorEventListener {
    private val sensors = context.getSystemService(Context.SENSOR_SERVICE) as SensorManager
    private var sink: EventChannel.EventSink? = null
    private var up: FloatArray? = null

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        val gravity = sensors.getDefaultSensor(Sensor.TYPE_GRAVITY)
            ?: sensors.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)
        val magnet = sensors.getDefaultSensor(Sensor.TYPE_MAGNETIC_FIELD)
        if (gravity == null || magnet == null) {
            events.error("no-compass", null, null)
            return
        }
        sink = events
        sensors.registerListener(this, gravity, SensorManager.SENSOR_DELAY_GAME)
        sensors.registerListener(this, magnet, SensorManager.SENSOR_DELAY_GAME)
    }

    override fun onCancel(arguments: Any?) {
        sensors.unregisterListener(this)
        sink = null
        up = null
    }

    override fun onSensorChanged(event: SensorEvent) {
        // At rest this sensor points up, not down.
        if (event.sensor.type != Sensor.TYPE_MAGNETIC_FIELD) {
            up = event.values.copyOf(3)
            return
        }
        val now = up ?: return
        sink?.success((now + event.values.copyOf(3)).map { it.toDouble() })
    }

    override fun onAccuracyChanged(sensor: Sensor, accuracy: Int) = Unit
}
