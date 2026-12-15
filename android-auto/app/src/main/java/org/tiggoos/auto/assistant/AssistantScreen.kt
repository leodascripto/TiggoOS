package org.tiggoos.auto.assistant

import android.Manifest
import android.content.pm.PackageManager
import android.os.SystemClock
import androidx.car.app.CarToast
import androidx.car.app.Screen
import androidx.car.app.model.Action
import androidx.car.app.model.ActionStrip
import androidx.car.app.model.CarIcon
import androidx.car.app.model.ItemList
import androidx.car.app.model.ListTemplate
import androidx.car.app.model.Row
import androidx.car.app.model.Template
import androidx.core.content.ContextCompat
import androidx.core.graphics.drawable.IconCompat
import androidx.lifecycle.DefaultLifecycleObserver
import androidx.lifecycle.LifecycleOwner
import org.tiggoos.auto.R

/** Talk button, the last reply and the brain's cards. Templates only, so it stays legal while driving. */
class AssistantScreen(private val assistant: Assistant) : Screen(assistant.ctx), DefaultLifecycleObserver {

    private var listening = false
    private var lastRefresh = 0L
    private val listener = Listener(carContext, onText = { text ->
        if (assistant.link?.say(text) != true) toast(R.string.assistant_offline)
    }, onEnd = { error ->
        listening = false
        if (error) toast(R.string.assistant_not_heard)
        invalidate()
    })

    init {
        lifecycle.addObserver(this)
    }

    override fun onStart(owner: LifecycleOwner) {
        if (assistant.link == null) assistant.reload() // maybe paired on the phone meanwhile
        assistant.link?.onChange = ::refresh
    }

    override fun onStop(owner: LifecycleOwner) {
        assistant.link?.onChange = {}
        listener.stop()
    }

    override fun onGetTemplate(): Template {
        val link = assistant.link
        val items = ItemList.Builder()
        val status = when {
            link == null -> getString(R.string.assistant_not_paired)
            listening -> getString(R.string.assistant_listening)
            link.thinking -> getString(R.string.assistant_thinking)
            link.state == AssistantLink.State.CONNECTING -> getString(R.string.assistant_connecting)
            link.state == AssistantLink.State.OFFLINE -> getString(R.string.assistant_offline)
            else -> null
        }
        val reply = link?.lastReply
        when {
            status != null -> items.addItem(Row.Builder().setTitle(getString(R.string.assistant_title)).addText(status).build())
            reply != null -> items.addItem(Row.Builder().setTitle(reply.label.ifBlank { getString(R.string.assistant_title) })
                .addText(reply.say.take(250)).build())
            else -> items.addItem(Row.Builder().setTitle(getString(R.string.assistant_title))
                .addText(getString(R.string.assistant_hint)).build())
        }
        link?.cards?.take(5)?.forEach { c ->
            items.addItem(Row.Builder()
                .setTitle((if (c.alert) "! " else "") + c.title.ifBlank { c.name })
                .addText(c.summary.ifBlank { c.name })
                .setBrowsable(true)
                .setOnClickListener { screenManager.push(CardScreen(carContext, c)) }
                .build())
        }
        val talk = Action.Builder()
            .setIcon(CarIcon.Builder(IconCompat.createWithResource(carContext, R.drawable.ic_mic)).build())
            .setTitle(getString(R.string.assistant_talk))
            .setOnClickListener(::talk)
            .build()
        return ListTemplate.Builder()
            .setTitle(getString(R.string.assistant_title))
            .setHeaderAction(Action.BACK)
            .setActionStrip(ActionStrip.Builder().addAction(talk).build())
            .setSingleList(items.build())
            .build()
    }

    private fun talk() {
        if (assistant.link == null) return toast(R.string.assistant_not_paired)
        if (ContextCompat.checkSelfPermission(carContext, Manifest.permission.RECORD_AUDIO) != PackageManager.PERMISSION_GRANTED) {
            carContext.requestPermissions(listOf(Manifest.permission.RECORD_AUDIO)) { granted, _ ->
                if (granted.isNotEmpty()) talk() else toast(R.string.assistant_mic_denied)
            }
            return
        }
        if (!listener.available) return toast(R.string.assistant_no_recognizer)
        listening = true
        invalidate()
        listener.start()
    }

    // hosts throttle template updates: at most one refresh per second
    private fun refresh() {
        val now = SystemClock.elapsedRealtime()
        if (now - lastRefresh >= 1000) {
            lastRefresh = now
            invalidate()
        }
    }

    private fun getString(id: Int) = carContext.getString(id)
    private fun toast(id: Int) = CarToast.makeText(carContext, id, CarToast.LENGTH_LONG).show()
}
