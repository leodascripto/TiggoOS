package org.tiggoos.auto.assistant

import android.app.Activity
import android.os.Bundle

/** tiggoos://notify/fuel : re-post the last car reading as a notification (phone and watch). Shows nothing. */
class NotifyActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        when (intent?.data?.lastPathSegment) {
            "fuel" -> CarNotifier.notifyFuel(this)
        }
        finish()
    }
}
