package org.tiggoos.auto.assistant

import android.app.Activity
import android.app.AlertDialog
import android.os.Bundle
import android.widget.Toast
import org.tiggoos.auto.R

/** Phone-side confirmation for a pairing link: a link alone never pairs without the owner's tap. */
class PairActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val server = intent?.data?.let(AssistantConfig::fromLink)
        if (server == null) {
            Toast.makeText(this, R.string.pair_invalid, Toast.LENGTH_LONG).show()
            finish()
            return
        }
        AlertDialog.Builder(this)
            .setTitle(R.string.pair_title)
            .setMessage(getString(R.string.pair_message, server.name, server.url))
            .setPositiveButton(R.string.pair_ok) { _, _ ->
                AssistantConfig.save(this, server)
                Toast.makeText(this, R.string.pair_done, Toast.LENGTH_SHORT).show()
            }
            .setNegativeButton(android.R.string.cancel, null)
            .setOnDismissListener { finish() }
            .show()
    }
}
