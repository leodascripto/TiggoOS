package org.tiggoos.auto.assistant

import androidx.car.app.CarContext
import androidx.car.app.hardware.CarHardwareManager
import androidx.car.app.hardware.common.CarValue
import androidx.car.app.hardware.common.OnCarDataAvailableListener
import androidx.car.app.hardware.info.EnergyLevel
import androidx.car.app.hardware.info.Mileage
import androidx.car.app.hardware.info.Speed
import androidx.core.content.ContextCompat
import org.json.JSONArray
import org.json.JSONObject
import org.tiggoos.auto.R
import java.util.Locale

/**
 * The car side of the assistant: answers the brain's "carro" requests with what Android Auto
 * exposes (read-only). A value the head unit does not provide is reported as such, never guessed.
 */
class CarAgent(private val ctx: CarContext) {

    /** request kinds this agent executes, announced to the brain */
    val kinds = listOf("carro")

    private val executor = ContextCompat.getMainExecutor(ctx)
    private val info = runCatching { ctx.getCarService(CarHardwareManager::class.java).carInfo }.getOrNull()

    private var speedKmh: Float? = null
    private var fuelPct: Float? = null
    private var rangeKm: Float? = null
    private var fuelLow: Boolean? = null
    private var odometerKm: Float? = null

    private val speedL = OnCarDataAvailableListener<Speed> { s -> speedKmh = s.displaySpeedMetersPerSecond.ok()?.times(3.6f) }
    private val energyL = OnCarDataAvailableListener<EnergyLevel> { e ->
        val wasLow = fuelLow == true
        fuelPct = e.fuelPercent.ok()
        rangeKm = e.rangeRemainingMeters.ok()?.div(1000f)
        fuelLow = e.energyIsLow.ok()
        CarNotifier.remember(ctx, fuelPct, rangeKm, null)
        if (fuelLow == true && !wasLow) CarNotifier.notifyFuel(ctx, low = true)
    }
    private val mileageL = OnCarDataAvailableListener<Mileage> { m ->
        odometerKm = m.odometerMeters.ok()?.div(1000f)
        CarNotifier.remember(ctx, null, null, odometerKm)
    }

    fun start() {
        val i = info ?: return
        runCatching { i.addSpeedListener(executor, speedL) }
        runCatching { i.addEnergyLevelListener(executor, energyL) }
        runCatching { i.addMileageListener(executor, mileageL) }
    }

    fun stop() {
        // end of the trip: leave the last fuel reading on the phone and watch
        if (fuelPct != null) CarNotifier.notifyFuel(ctx, low = fuelLow == true)
        val i = info ?: return
        runCatching { i.removeSpeedListener(speedL) }
        runCatching { i.removeEnergyLevelListener(energyL) }
        runCatching { i.removeMileageListener(mileageL) }
    }

    /** answer an `agente-pedido`; `intencao` is {kind:'carro', dado:'status'|'velocidade'|'combustivel'|'km'|'marcha'} */
    fun answer(intencao: JSONObject): JSONObject {
        val say = when (intencao.optString("dado")) {
            "velocidade" -> speed()
            "combustivel" -> fuel()
            "km" -> odometer()
            "marcha" -> ctx.getString(R.string.car_gear_na)
            else -> listOf(speed(), fuel(), odometer()).joinToString(" ")
        }
        val items = JSONArray()
        speedKmh?.let { items.put(item(ctx.getString(R.string.car_speed), fmt("%.0f km/h", it))) }
        fuelPct?.let { items.put(item(ctx.getString(R.string.car_fuel), fmt("%.0f%%", it))) }
        rangeKm?.let { items.put(item(ctx.getString(R.string.car_range), fmt("%.0f km", it))) }
        odometerKm?.let { items.put(item(ctx.getString(R.string.car_odometer), fmt("%.0f km", it))) }
        return JSONObject().put("say", say).put("label", ctx.getString(R.string.car_label)).put("items", items)
            .put("mood", "normal")
    }

    private fun speed() = speedKmh?.let { ctx.getString(R.string.car_say_speed, fmt("%.0f", it)) }
        ?: ctx.getString(R.string.car_say_speed_na)

    private fun fuel(): String {
        val p = fuelPct ?: return ctx.getString(R.string.car_say_fuel_na)
        var s = ctx.getString(R.string.car_say_fuel, fmt("%.0f", p))
        rangeKm?.let { s += " " + ctx.getString(R.string.car_say_range, fmt("%.0f", it)) }
        if (fuelLow == true) s += " " + ctx.getString(R.string.car_say_fuel_low)
        return s
    }

    private fun odometer() = odometerKm?.let { ctx.getString(R.string.car_say_odometer, fmt("%.0f", it)) }
        ?: ctx.getString(R.string.car_say_odometer_na)

    private fun item(title: String, detail: String) = JSONObject().put("title", title).put("detail", detail)
    private fun fmt(f: String, v: Float) = String.format(Locale.getDefault(), f, v)
    private fun <T> CarValue<T>.ok(): T? = if (status == CarValue.STATUS_SUCCESS) value else null
}
