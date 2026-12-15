package org.tiggoos.auto.assistant

import androidx.car.app.CarContext
import androidx.lifecycle.DefaultLifecycleObserver
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleOwner
import org.tiggoos.auto.R

/** Everything the assistant needs for one Android Auto session; lives and dies with the session. */
class Assistant(val ctx: CarContext, sessionLifecycle: Lifecycle) : DefaultLifecycleObserver {
    val agent = CarAgent(ctx)
    private val speaker = Speaker(ctx)
    var link: AssistantLink? = null; private set

    init {
        sessionLifecycle.addObserver(this)
    }

    override fun onCreate(owner: LifecycleOwner) {
        agent.start()
        reload()
    }

    /** (re)read the pairing; called again after pairing on the phone */
    fun reload() {
        link?.stop()
        link = AssistantConfig.load(ctx)?.let { s ->
            AssistantLink(s, ctx.getString(R.string.assistant_screen_name), agent).also { l ->
                l.onOwnReply = { r -> speaker.say(r.say) }
                l.start()
            }
        }
    }

    override fun onDestroy(owner: LifecycleOwner) {
        link?.stop()
        agent.stop()
        speaker.shutdown()
    }
}
