package app.pilo.ay

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import kotlin.math.abs
import kotlin.math.sqrt

class Shake(context: Context, private val onShake: () -> Unit) : SensorEventListener {
    private val sensors = context.getSystemService(Context.SENSOR_SERVICE) as SensorManager
    private val motion = sensors.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)
    private val jolts = ArrayDeque<Long>()

    fun resume() {
        if (motion != null) sensors.registerListener(this, motion, SensorManager.SENSOR_DELAY_UI)
    }

    fun pause() = sensors.unregisterListener(this)

    override fun onSensorChanged(event: SensorEvent) {
        val (x, y, z) = event.values
        if (abs(sqrt(x * x + y * y + z * z) - SensorManager.GRAVITY_EARTH) < JOLT) return
        if (jolts.isNotEmpty() && event.timestamp - jolts.last() < GAP) return
        jolts.addLast(event.timestamp)
        while (event.timestamp - jolts.first() > WINDOW) jolts.removeFirst()
        if (jolts.size >= 3) {
            jolts.clear()
            onShake()
        }
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) = Unit

    private companion object {
        const val JOLT = 11f
        const val GAP = 100_000_000L
        const val WINDOW = 900_000_000L
    }
}
