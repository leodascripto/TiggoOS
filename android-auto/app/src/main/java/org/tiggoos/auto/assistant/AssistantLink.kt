package org.tiggoos.auto.assistant

import android.os.Handler
import android.os.Looper
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.Response
import okhttp3.WebSocket
import okhttp3.WebSocketListener
import org.json.JSONArray
import org.json.JSONObject
import java.net.URLEncoder
import java.util.concurrent.TimeUnit

/**
 * The car as a screen + agent of a self-hosted assistant brain, over one WebSocket (protocol v1,
 * documented in docs/assistant-protocol.md). The brain does the thinking; this side shows, speaks,
 * sends what the driver said and answers car-data requests. All callbacks run on the main thread.
 */
class AssistantLink(
    private val server: AssistantServer,
    private val screenName: String,
    private val agent: CarAgent,
) {
    enum class State { CONNECTING, ONLINE, OFFLINE }

    data class Reply(val label: String, val say: String, val items: List<Pair<String, String>>, val mine: Boolean)
    data class Card(val id: String, val name: String, val title: String, val summary: String,
                    val lines: List<Pair<String, String>>, val alert: Boolean)

    var state = State.OFFLINE; private set
    var lastReply: Reply? = null; private set
    var cards: List<Card> = emptyList(); private set
    var thinking = false; private set

    /** UI refresh hook */
    var onChange: () -> Unit = {}
    /** a reply to something said in this car: speak it */
    var onOwnReply: (Reply) -> Unit = {}

    private val main = Handler(Looper.getMainLooper())
    private val http = OkHttpClient.Builder().pingInterval(20, TimeUnit.SECONDS)
        .connectTimeout(5, TimeUnit.SECONDS).build()
    private var ws: WebSocket? = null
    private var myId: String? = null
    private var running = false
    private var rpcSeq = 0
    private var retryMs = 2_000L

    fun start() {
        if (running) return
        running = true
        connect()
    }

    fun stop() {
        running = false
        main.removeCallbacksAndMessages(null)
        ws?.close(1000, null)
        ws = null
        state = State.OFFLINE
    }

    /** text the driver said; false when offline */
    fun say(text: String): Boolean {
        val w = ws ?: return false
        if (state != State.ONLINE) return false
        thinking = true
        onChange()
        return w.send(JSONObject().put("type", "texto").put("texto", text).toString())
    }

    private fun connect() {
        if (!running) return
        state = State.CONNECTING
        onChange()
        val url = server.url + "?chave=" + URLEncoder.encode(server.key, "UTF-8")
        ws = http.newWebSocket(Request.Builder().url(url.replaceFirst("ws://", "http://")).build(), object : WebSocketListener() {
            override fun onOpen(webSocket: WebSocket, response: Response) = main.post {
                retryMs = 2_000L
                webSocket.send(JSONObject().put("type", "ola").put("nome", screenName).put("tipo", "carro")
                    .put("agente", JSONArray(agent.kinds)).toString())
            }.let { }

            override fun onMessage(webSocket: WebSocket, text: String) = main.post { handle(webSocket, text) }.let { }

            override fun onClosed(webSocket: WebSocket, code: Int, reason: String) = main.post { lost(webSocket) }.let { }

            override fun onFailure(webSocket: WebSocket, t: Throwable, response: Response?) = main.post { lost(webSocket) }.let { }
        })
    }

    private fun lost(w: WebSocket) {
        if (w !== ws) return
        ws = null
        myId = null
        thinking = false
        state = State.OFFLINE
        onChange()
        if (running) {
            main.postDelayed(::connect, retryMs)
            retryMs = (retryMs * 2).coerceAtMost(60_000L)
        }
    }

    private fun handle(w: WebSocket, raw: String) {
        if (w !== ws) return
        val m = runCatching { JSONObject(raw) }.getOrNull() ?: return
        when (m.optString("type")) {
            "ola" -> {
                myId = m.optString("id").ifEmpty { null }
                state = State.ONLINE
                fetchCards()
                onChange()
            }
            "ouviu" -> if (m.optString("origem") == myId) { thinking = true; onChange() }
            "resposta" -> {
                val origin = m.optString("origem", "")
                val mine = origin.isNotEmpty() && origin == myId
                if (origin.isNotEmpty() && !mine) return // another screen's conversation
                val items = m.optJSONArray("items").objects().map { it.optString("title") to it.optString("detail") }
                val r = Reply(m.optString("label"), m.optString("say"), items, mine)
                lastReply = r
                if (mine) { thinking = false; onOwnReply(r) }
                onChange()
            }
            "agente-pedido" -> {
                val id = m.optString("id")
                val intent = m.optJSONObject("intencao") ?: JSONObject()
                val answer = if (intent.optString("kind") in agent.kinds) agent.answer(intent)
                else JSONObject().put("say", "").put("label", "CAR")
                w.send(answer.put("type", "agente-resposta").put("id", id).toString())
            }
            "cartoes-mudou" -> fetchCards()
            "rpc" -> if (m.optBoolean("ok")) parseCards(m.opt("valor"))
        }
    }

    private fun fetchCards() {
        ws?.send(JSONObject().put("type", "rpc").put("id", "c${++rpcSeq}").put("metodo", "cartoes")
            .put("args", JSONObject()).toString())
    }

    private fun parseCards(v: Any?) {
        val arr = when (v) {
            is JSONArray -> v
            is JSONObject -> v.optJSONArray("cartoes") ?: return
            else -> return
        }
        cards = arr.objects().map { c ->
            Card(c.optString("id"), c.optString("nome"), c.optString("titulo"), c.optString("resumo"),
                c.optJSONArray("linhas").objects().map { it.optString("texto") to it.optString("detalhe") },
                c.optBoolean("alerta"))
        }
        onChange()
    }

    private fun JSONArray?.objects(): List<JSONObject> =
        if (this == null) emptyList() else (0 until length()).mapNotNull { optJSONObject(it) }
}
