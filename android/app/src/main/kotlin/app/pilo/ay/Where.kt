package app.pilo.ay

import android.Manifest
import android.app.Activity
import android.content.Context
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.MethodChannel

class Where(private val activity: Activity) : LocationListener {
    private val places = activity.getSystemService(Context.LOCATION_SERVICE) as LocationManager
    private val clock = Handler(Looper.getMainLooper())
    private var waiting: MethodChannel.Result? = null

    fun ask(result: MethodChannel.Result) {
        fail("unknown")
        waiting = result
        if (isAllowed()) look() else activity.requestPermissions(arrayOf(PERMISSION), REQUEST)
    }

    fun askQuietly(result: MethodChannel.Result) {
        if (waiting != null) return result.error("busy", null, null)
        if (!isAllowed()) return result.error("denied", null, null)
        waiting = result
        look()
    }

    private fun isAllowed() =
        activity.checkSelfPermission(PERMISSION) == PackageManager.PERMISSION_GRANTED

    fun answered(request: Int, grants: IntArray) {
        if (request != REQUEST) return
        if (grants.firstOrNull() == PackageManager.PERMISSION_GRANTED) look() else fail("denied")
    }

    fun close() = fail("unknown")

    @Suppress("DEPRECATION")
    private fun look() {
        val provider = when {
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.S &&
                LocationManager.FUSED_PROVIDER in places.allProviders -> LocationManager.FUSED_PROVIDER
            else -> LocationManager.NETWORK_PROVIDER
        }
        try {
            if (!places.isProviderEnabled(provider)) return fail("unknown")
            val last = places.getLastKnownLocation(provider)
            if (last != null && System.currentTimeMillis() - last.time < FRESH) {
                return onLocationChanged(last)
            }
            places.requestSingleUpdate(provider, this, Looper.getMainLooper())
            clock.postDelayed({ fail("unknown") }, PATIENCE)
        } catch (_: SecurityException) {
            fail("denied")
        } catch (_: IllegalArgumentException) {
            fail("unknown")
        }
    }

    override fun onLocationChanged(location: Location) {
        val result = stop() ?: return
        result.success(listOf(location.latitude, location.longitude))
    }

    override fun onProviderDisabled(provider: String) = fail("unknown")

    override fun onProviderEnabled(provider: String) = Unit

    @Deprecated("Deprecated in Java")
    override fun onStatusChanged(provider: String?, status: Int, extras: Bundle?) = Unit

    private fun fail(code: String) {
        stop()?.error(code, null, null)
    }

    private fun stop(): MethodChannel.Result? {
        clock.removeCallbacksAndMessages(null)
        places.removeUpdates(this)
        return waiting.also { waiting = null }
    }

    private companion object {
        const val PERMISSION = Manifest.permission.ACCESS_COARSE_LOCATION
        const val REQUEST = 4711
        const val FRESH = 30 * 60 * 1000L
        const val PATIENCE = 15 * 1000L
    }
}
