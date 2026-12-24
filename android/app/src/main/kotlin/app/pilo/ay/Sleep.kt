package app.pilo.ay

import android.app.Activity
import android.content.pm.PackageManager
import android.health.connect.HealthConnectException
import android.health.connect.HealthConnectManager
import android.health.connect.ReadRecordsRequestUsingFilters
import android.health.connect.ReadRecordsResponse
import android.health.connect.TimeInstantRangeFilter
import android.health.connect.datatypes.SleepSessionRecord
import android.os.Build
import android.os.OutcomeReceiver
import androidx.annotation.RequiresApi
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.time.Instant

class Sleep(private val activity: Activity) {
    private var waiting: MethodChannel.Result? = null

    fun answer(call: MethodCall, result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            return if (call.method == "available") {
                result.success(false)
            } else {
                result.error("unavailable", null, null)
            }
        }
        when (call.method) {
            "available" ->
                result.success(activity.getSystemService(HealthConnectManager::class.java) != null)
            "allowed" -> result.success(isAllowed())
            "ask" -> ask(result)
            "read" -> read(Instant.ofEpochMilli(call.arguments<Long>()!!), result)
            else -> result.notImplemented()
        }
    }

    fun answered(request: Int, grants: IntArray) {
        if (request != REQUEST) return
        waiting?.success(grants.firstOrNull() == PackageManager.PERMISSION_GRANTED)
        waiting = null
    }

    fun close() {
        waiting?.success(false)
        waiting = null
    }

    private fun isAllowed() =
        activity.checkSelfPermission(PERMISSION) == PackageManager.PERMISSION_GRANTED

    private fun ask(result: MethodChannel.Result) {
        if (waiting != null) return result.error("busy", null, null)
        if (isAllowed()) return result.success(true)
        waiting = result
        activity.requestPermissions(arrayOf(PERMISSION), REQUEST)
    }

    @RequiresApi(Build.VERSION_CODES.UPSIDE_DOWN_CAKE)
    private fun read(from: Instant, result: MethodChannel.Result) {
        val manager = activity.getSystemService(HealthConnectManager::class.java)
            ?: return result.error("unavailable", null, null)
        val request = ReadRecordsRequestUsingFilters.Builder(SleepSessionRecord::class.java)
            .setTimeRangeFilter(TimeInstantRangeFilter.Builder().setStartTime(from).build())
            .build()
        manager.readRecords(
            request,
            activity.mainExecutor,
            object :
                OutcomeReceiver<ReadRecordsResponse<SleepSessionRecord>, HealthConnectException> {
                override fun onResult(response: ReadRecordsResponse<SleepSessionRecord>) =
                    result.success(response.records.flatMap(::asleep))

                override fun onError(error: HealthConnectException) =
                    result.error("unknown", null, null)
            },
        )
    }

    @RequiresApi(Build.VERSION_CODES.UPSIDE_DOWN_CAKE)
    private fun asleep(night: SleepSessionRecord): List<List<Any>> {
        val source = night.metadata.dataOrigin.packageName.orEmpty()
        if (night.stages.isEmpty()) return listOf(span(night.startTime, night.endTime, source))
        return night.stages
            .filterNot {
                it.type == SleepSessionRecord.StageType.STAGE_TYPE_AWAKE ||
                    it.type == SleepSessionRecord.StageType.STAGE_TYPE_AWAKE_IN_BED ||
                    it.type == SleepSessionRecord.StageType.STAGE_TYPE_AWAKE_OUT_OF_BED
            }
            .map { span(it.startTime, it.endTime, source) }
    }

    private fun span(from: Instant, to: Instant, source: String) =
        listOf(from.toEpochMilli(), to.toEpochMilli(), source)

    private companion object {
        const val PERMISSION = "android.permission.health.READ_SLEEP"
        const val REQUEST = 4712
    }
}
