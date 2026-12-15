package org.tiggoos.auto.assistant

import android.content.Context
import android.net.Uri

/**
 * Pairing with a self-hosted assistant ("brain") on the owner's home network.
 * Stored only in this app's private preferences (allowBackup=false). Never logged.
 */
data class AssistantServer(val name: String, val url: String, val key: String)

object AssistantConfig {
    private const val PREFS = "assistant"

    fun load(ctx: Context): AssistantServer? {
        val p = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val url = p.getString("url", null) ?: return null
        val key = p.getString("key", null) ?: return null
        return AssistantServer(p.getString("name", null) ?: "assistant", url, key)
    }

    fun save(ctx: Context, s: AssistantServer) {
        ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            .putString("name", s.name).putString("url", s.url).putString("key", s.key).apply()
    }

    fun clear(ctx: Context) {
        ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().clear().apply()
    }

    /**
     * Only plain ws:// to private addresses: home LAN (10/8, 172.16/12, 192.168/16) or a
     * Tailscale-style CGNAT range (100.64/10). The traffic never goes to a public host.
     */
    fun isPrivateWsUrl(url: String): Boolean {
        val m = Regex("""^ws://(\d+)\.(\d+)\.(\d+)\.(\d+):\d+(/[\w\-/]*)?$""").matchEntire(url) ?: return false
        val (a, b) = m.groupValues[1].toInt() to m.groupValues[2].toInt()
        return a == 10 || (a == 192 && b == 168) || (a == 172 && b in 16..31) || (a == 100 && b in 64..127)
    }

    /** tiggoos://pair-assistant?name=&url=&key= */
    fun fromLink(uri: Uri): AssistantServer? {
        if (uri.scheme != "tiggoos" || uri.host != "pair-assistant") return null
        val url = uri.getQueryParameter("url") ?: return null
        val key = uri.getQueryParameter("key")?.takeIf { it.length >= 16 } ?: return null
        if (!isPrivateWsUrl(url)) return null
        val name = uri.getQueryParameter("name")?.take(30)?.ifBlank { null } ?: "assistant"
        return AssistantServer(name, url, key)
    }
}
