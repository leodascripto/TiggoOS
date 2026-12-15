package org.tiggoos.auto

import android.content.Intent
import androidx.car.app.CarAppService
import androidx.car.app.Screen
import androidx.car.app.Session
import androidx.car.app.validation.HostValidator
import org.tiggoos.auto.assistant.Assistant

/**
 * TiggoOS for Android Auto: runs on the phone and is projected on the factory head unit.
 * Read-only: uses only the vehicle data Android Auto exposes to apps. Optional assistant: a self-hosted
 * brain on the owner's network (see docs/assistant-protocol.md).
 */
class TiggoCarAppService : CarAppService() {

    // Development build: accept any host (Android Auto, Desktop Head Unit).
    // A release build must restrict this to known hosts (R.array.hosts_allowlist_sample).
    override fun createHostValidator(): HostValidator = HostValidator.ALLOW_ALL_HOSTS_VALIDATOR

    override fun onCreateSession(): Session = object : Session() {
        override fun onCreateScreen(intent: Intent): Screen =
            HomeScreen(carContext, Assistant(carContext, lifecycle))
    }
}
