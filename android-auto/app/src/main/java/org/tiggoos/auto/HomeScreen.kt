package org.tiggoos.auto

import androidx.car.app.CarContext
import androidx.car.app.Screen
import androidx.car.app.model.Action
import androidx.car.app.model.CarIcon
import androidx.car.app.model.ItemList
import androidx.car.app.model.ListTemplate
import androidx.car.app.model.Row
import androidx.car.app.model.Template
import androidx.core.graphics.drawable.IconCompat
import org.tiggoos.auto.assistant.Assistant
import org.tiggoos.auto.assistant.AssistantScreen

class HomeScreen(carContext: CarContext, private val assistant: Assistant) : Screen(carContext) {

    override fun onGetTemplate(): Template {
        val items = ItemList.Builder()
            .addItem(
                Row.Builder()
                    .setTitle(carContext.getString(R.string.assistant_title))
                    .addText(carContext.getString(R.string.assistant_home_text))
                    .setImage(icon(R.drawable.ic_mic))
                    .setBrowsable(true)
                    .setOnClickListener { screenManager.push(AssistantScreen(assistant)) }
                    .build()
            )
            .addItem(
                Row.Builder()
                    .setTitle("Vehicle")
                    .addText("Speed, fuel, odometer and model reported by the car")
                    .setImage(icon(R.drawable.ic_car))
                    .setBrowsable(true)
                    .setOnClickListener { screenManager.push(VehicleScreen(carContext)) }
                    .build()
            )
            .addItem(
                Row.Builder()
                    .setTitle("About")
                    .addText("Android Auto host and TiggoOS version")
                    .setImage(icon(R.drawable.ic_info))
                    .setBrowsable(true)
                    .setOnClickListener { screenManager.push(AboutScreen(carContext)) }
                    .build()
            )
            .build()

        return ListTemplate.Builder()
            .setTitle("TiggoOS")
            .setHeaderAction(Action.APP_ICON)
            .setSingleList(items)
            .build()
    }

    private fun icon(res: Int) =
        CarIcon.Builder(IconCompat.createWithResource(carContext, res)).build()
}
