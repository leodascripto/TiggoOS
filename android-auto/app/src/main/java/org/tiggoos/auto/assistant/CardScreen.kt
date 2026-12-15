package org.tiggoos.auto.assistant

import androidx.car.app.CarContext
import androidx.car.app.Screen
import androidx.car.app.model.Action
import androidx.car.app.model.Pane
import androidx.car.app.model.PaneTemplate
import androidx.car.app.model.Row
import androidx.car.app.model.Template

/** One card from the brain: title, summary and up to four lines. */
class CardScreen(ctx: CarContext, private val card: AssistantLink.Card) : Screen(ctx) {
    override fun onGetTemplate(): Template {
        val pane = Pane.Builder()
        if (card.summary.isNotBlank()) pane.addRow(Row.Builder().setTitle(card.summary.take(120)).build())
        card.lines.take(3).forEach { (text, detail) ->
            val r = Row.Builder().setTitle(text.ifBlank { "-" }.take(120))
            if (detail.isNotBlank()) r.addText(detail.take(160))
            pane.addRow(r.build())
        }
        if (card.summary.isBlank() && card.lines.isEmpty()) pane.addRow(Row.Builder().setTitle(card.name).build())
        return PaneTemplate.Builder(pane.build())
            .setTitle(card.title.ifBlank { card.name })
            .setHeaderAction(Action.BACK)
            .build()
    }
}
