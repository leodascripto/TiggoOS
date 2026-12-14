package org.tiggoos.auto

import androidx.car.app.CarContext
import androidx.car.app.Screen
import androidx.car.app.model.Action
import androidx.car.app.model.Pane
import androidx.car.app.model.PaneTemplate
import androidx.car.app.model.Row
import androidx.car.app.model.Template

class AboutScreen(carContext: CarContext) : Screen(carContext) {

    override fun onGetTemplate(): Template {
        val host = carContext.hostInfo
        val pane = Pane.Builder()
            .addRow(row("TiggoOS", "Android Auto app ${BuildConfigLite.VERSION}, open source research project"))
            .addRow(row("Android Auto host", "${host?.packageName ?: "unknown"} (uid ${host?.uid ?: "-"})"))
            .addRow(row("Car App API level", carContext.carAppApiLevel.toString()))
            .addRow(row("Safety", "Read-only. Never sends commands to the vehicle."))
            .build()
        return PaneTemplate.Builder(pane)
            .setTitle("About")
            .setHeaderAction(Action.BACK)
            .build()
    }

    private fun row(title: String, text: String) = Row.Builder().setTitle(title).addText(text).build()
}

private object BuildConfigLite {
    const val VERSION = "0.1.0"
}
