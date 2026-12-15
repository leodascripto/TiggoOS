package org.tiggoos.auto

import android.Manifest
import android.app.Activity
import android.os.Build
import android.os.Bundle
import android.view.Gravity
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import org.tiggoos.auto.assistant.AssistantConfig
import org.tiggoos.auto.assistant.CarNotifier

/** Small phone screen: pairing status and a button to resend the last fuel reading (phone + watch). */
class PhoneActivity : Activity() {
    private lateinit var status: TextView

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= 33) requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 1)
        val pad = (24 * resources.displayMetrics.density).toInt()
        status = TextView(this).apply { textSize = 18f }
        val fuel = Button(this).apply {
            setText(R.string.phone_send_fuel)
            setOnClickListener { CarNotifier.notifyFuel(this@PhoneActivity) }
        }
        setContentView(LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_HORIZONTAL
            setPadding(pad, pad * 3, pad, pad)
            addView(TextView(context).apply { setText(R.string.app_name); textSize = 28f })
            addView(status)
            addView(fuel)
        })
    }

    override fun onResume() {
        super.onResume()
        val s = AssistantConfig.load(this)
        status.text = if (s == null) getString(R.string.assistant_not_paired)
        else getString(R.string.phone_paired, s.name)
    }
}
