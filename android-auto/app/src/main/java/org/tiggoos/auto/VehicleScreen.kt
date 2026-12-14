package org.tiggoos.auto

import android.os.SystemClock
import androidx.car.app.CarContext
import androidx.car.app.Screen
import androidx.car.app.hardware.CarHardwareManager
import androidx.car.app.hardware.common.CarValue
import androidx.car.app.hardware.common.OnCarDataAvailableListener
import androidx.car.app.hardware.info.EnergyLevel
import androidx.car.app.hardware.info.Mileage
import androidx.car.app.hardware.info.Model
import androidx.car.app.hardware.info.Speed
import androidx.car.app.model.Action
import androidx.car.app.model.ItemList
import androidx.car.app.model.ListTemplate
import androidx.car.app.model.Row
import androidx.car.app.model.Template
import androidx.core.content.ContextCompat
import androidx.lifecycle.DefaultLifecycleObserver
import androidx.lifecycle.LifecycleOwner
import java.util.Locale

/** Live vehicle data. Every value shows its availability status instead of guessing. */
class VehicleScreen(carContext: CarContext) : Screen(carContext), DefaultLifecycleObserver {

    private val executor = ContextCompat.getMainExecutor(carContext)
    private val info = carContext.getCarService(CarHardwareManager::class.java).carInfo

    private var model = "loading"
    private var speed = "waiting"
    private var fuel = "waiting"
    private var odometer = "waiting"
    private var lastRefresh = 0L

    private val speedListener = OnCarDataAvailableListener<Speed> { s ->
        speed = s.displaySpeedMetersPerSecond.fmt { "%.0f km/h".format(Locale.US, it * 3.6f) }
        refresh()
    }
    private val energyListener = OnCarDataAvailableListener<EnergyLevel> { e ->
        fuel = e.fuelPercent.fmt { "%.0f %%".format(Locale.US, it) }
        refresh()
    }
    private val mileageListener = OnCarDataAvailableListener<Mileage> { m ->
        odometer = m.odometerMeters.fmt { "%.0f km".format(Locale.US, it / 1000f) }
        refresh()
    }

    init {
        lifecycle.addObserver(this)
    }

    override fun onCreate(owner: LifecycleOwner) {
        info.fetchModel(executor) { m: Model ->
            val parts = listOf(m.manufacturer, m.name, m.year).mapNotNull { v ->
                v.value?.toString()?.takeIf { v.status == CarValue.STATUS_SUCCESS }
            }
            model = parts.joinToString(" ").ifEmpty { status(m.name.status) }
            invalidate()
        }
        safely({ speed = it }) { info.addSpeedListener(executor, speedListener) }
        safely({ fuel = it }) { info.addEnergyLevelListener(executor, energyListener) }
        safely({ odometer = it }) { info.addMileageListener(executor, mileageListener) }
    }

    override fun onDestroy(owner: LifecycleOwner) {
        runCatching { info.removeSpeedListener(speedListener) }
        runCatching { info.removeEnergyLevelListener(energyListener) }
        runCatching { info.removeMileageListener(mileageListener) }
    }

    override fun onGetTemplate(): Template {
        val night = if (carContext.isDarkMode) "Night" else "Day"
        val list = ItemList.Builder()
            .addItem(row("Model", model))
            .addItem(row("Speed", speed))
            .addItem(row("Fuel", fuel))
            .addItem(row("Odometer", odometer))
            .addItem(row("Display mode", night))
            .build()
        return ListTemplate.Builder()
            .setTitle("Vehicle")
            .setHeaderAction(Action.BACK)
            .setSingleList(list)
            .build()
    }

    // Host limits template updates; refresh at most once per second.
    private fun refresh() {
        val now = SystemClock.elapsedRealtime()
        if (now - lastRefresh >= 1000) {
            lastRefresh = now
            invalidate()
        }
    }

    private fun row(title: String, value: String) =
        Row.Builder().setTitle(title).addText(value).build()

    private inline fun safely(onError: (String) -> Unit, block: () -> Unit) {
        try {
            block()
        } catch (e: SecurityException) {
            onError("permission denied")
        } catch (e: Exception) {
            onError("not supported by this host")
        }
    }

    private fun <T> CarValue<T>.fmt(f: (T) -> String): String {
        val v = value
        return if (status == CarValue.STATUS_SUCCESS && v != null) f(v) else status(status)
    }

    private fun status(s: Int) = when (s) {
        CarValue.STATUS_UNIMPLEMENTED -> "not provided by this car"
        CarValue.STATUS_UNAVAILABLE -> "unavailable"
        CarValue.STATUS_UNKNOWN -> "unknown"
        else -> "no data"
    }
}
