package org.tiggoos.auto

import android.content.Intent
import androidx.car.app.CarAppService
import androidx.car.app.Screen
import androidx.car.app.Session
import androidx.car.app.validation.HostValidator

/**
 * TiggoOS for Android Auto: runs on the phone and is projected on the factory head unit.
 * Read-only: uses only the vehicle data Android Auto exposes to apps.
 */
class TiggoCarAppService : CarAppService() {

    // Development build: accept any host (Android Auto, Desktop Head Unit).
    // A release build must restrict this to known hosts (R.array.hosts_allowlist_sample).
    override fun createHostValidator(): HostValidator = HostValidator.ALLOW_ALL_HOSTS_VALIDATOR

    override fun onCreateSession(): Session = object : Session() {
        override fun onCreateScreen(intent: Intent): Screen = HomeScreen(carContext)
    }
}
