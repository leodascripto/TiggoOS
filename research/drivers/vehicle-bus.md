# Vehicle data exposed by the head unit (via Android Auto)

What the factory head unit forwards from the car to a projected phone. Indicates which vehicle signals the unit already receives (CAN, via its MCU) and could feed a future TiggoOS HMI.
Method: phone's own Android Auto state (`scripts/hu-capture.sh`, read-only). Nothing is sent to the car.

| Item | Observation (2026-12-14, parked) | Confidence | Relevance |
|---|---|---|---|
| Supported sensors | AA ids [2, 6, 7, 9, 10, 11, 17] | HIGH | Signal list the unit can provide |
| 2 speed | float 0.0, ~1 Hz while parked | HIGH (id), MEDIUM (rate) | Vehicle speed available to HU |
| 6 parking brake | 0/1 toggles observed | HIGH | Parking brake state available |
| 7 gear | 101 (= GEAR_PARK in AA constants) | HIGH | Gear position available (P/R/D) |
| 9 night | 0/1 follows day/night | HIGH | Light sensor or headlight state |
| 11 driving status | 0 / 11 (restriction bitmask) | HIGH | HU computes driving restrictions |
| 10, 17 | Advertised, no events yet | LOW (meaning unconfirmed) | Needs a driving session |
| Not advertised | compass, RPM, odometer, fuel, HVAC, doors, tire pressure, GPS/IMU to phone | HIGH (absent from list) | Phone uses its own GPS; no deep vehicle data via AA |
| Keys | 84 SEARCH (voice), 87 NEXT, 88 PREV, 126 PLAY, 127 PAUSE, 65537 (AA-specific, UNKNOWN) | HIGH | Steering wheel/media keys mapped; call keys go via Bluetooth HFP |
| Volume keys | Not forwarded to the phone (0 AA input events while pressed); handled by the head unit amplifier | MEDIUM | Normal AA behavior; volume control lives in the HU/MCU |
| Touch | touchscreenType 2, no rotary/dpad/touchpad, has search button | MEDIUM (type mapping) | Touch-only HMI |
| Audio | MEDIA and GUIDANCE streams 48 kHz; mic 16 kHz | HIGH | Separate nav-prompt channel (ducking) |

Next: driving session with a Maps/Waze route and wheel buttons to confirm ids 10/17, speed rate and key events.
