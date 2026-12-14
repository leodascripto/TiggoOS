#!/usr/bin/env bash
# Passive head unit identification and interface survey.
# Read-only: everything comes from the phone's own Android Auto state and from radio scans.
# Nothing is sent to or changed in the car.
#
# Setup: phone with USB debugging -> USB cable -> this laptop.
#        Same phone connected to the car via wireless Android Auto.
#        Best session: start a route in Maps/Waze, drive a short loop, shift gears,
#        use steering wheel buttons (volume, next/prev, voice), toggle headlights.
#
# Usage: scripts/hu-capture.sh [seconds=300] [car-bt-name-filter]
# Output: captures/<timestamp>/ (gitignored: may contain personal data, review before sharing)
set -u
export LC_ALL=C
SECS=${1:-300}
FILTER=${2:-'Chery|Tigg|CAOA|Lion|Cloudrive'}
EVERY=20   # dumpsys snapshot interval (AA keeps only a short ring buffer of sensor events)
OUT="$(cd "$(dirname "$0")/.." && pwd)/captures/$(date +%Y%m%d-%H%M%S)"
mkdir -p "$OUT/snapshots"
say(){ echo "[hu-capture] $*"; }
GH=com.google.android.projection.gearhead

# 1. Phone / Android Auto
if adb get-state >/dev/null 2>&1; then
  say "phone: $(adb shell getprop ro.product.model | tr -d '\r'), Android $(adb shell getprop ro.build.version.release | tr -d '\r')"
  adb shell dumpsys package $GH | grep -m1 versionName > "$OUT/android-auto-version.txt"
  START=$(adb shell date '+%m-%d %H:%M:%S.000' | tr -d '\r')
  say "capturing ${SECS}s (snapshot every ${EVERY}s). Connect Android Auto, start a route, drive, press wheel buttons..."
  timeout "$SECS" adb logcat -v time -T "$START" 2>/dev/null \
    | grep -aE ' [VDIWE]/(CAR\.|GH\.|ADU\.|CarApp)' > "$OUT/android-auto-log.txt" &
  LOGPID=$!
  end=$((SECONDS + SECS)); n=0
  while [ $SECONDS -lt $end ]; do
    adb shell dumpsys activity service $GH > "$OUT/snapshots/$(printf %03d $n).txt" 2>/dev/null
    n=$((n + 1)); sleep $EVERY
  done
  wait $LOGPID 2>/dev/null
  say "snapshots: $n, log lines: $(wc -l < "$OUT/android-auto-log.txt")"
else
  say "no phone via adb (enable USB debugging and accept the prompt); skipping phone capture"
fi

# 2. Bluetooth (laptop scan; no pairing)
say "bluetooth scan 20s..."
bluetoothctl --timeout 20 scan on >/dev/null 2>&1
bluetoothctl devices | grep -iE "$FILTER" > "$OUT/bt-devices.txt"
while read -r _ mac name; do
  { echo "== $name ($mac)"; bluetoothctl info "$mac" | grep -E 'Name|Class|Icon|UUID|Modalias|Manufacturer'; } >> "$OUT/bt-info.txt"
done < "$OUT/bt-devices.txt"

# 3. Wi-Fi (passive list of visible networks)
nmcli -f SSID,BSSID,CHAN,FREQ,SIGNAL,SECURITY dev wifi list --rescan yes > "$OUT/wifi-all.txt" 2>/dev/null
grep -iE "$FILTER|Hotspot-|DIRECT|CarPlay|AndroidAuto" "$OUT/wifi-all.txt" > "$OUT/wifi-car.txt"

# 4. Summary (technical data only; identifiers are not printed)
S="$OUT/summary.txt"
{
  echo "# hu-capture summary $(date -Iseconds)"
  if ls "$OUT"/snapshots/*.txt >/dev/null 2>&1; then
    last=$(ls "$OUT"/snapshots/*.txt | tail -1)
    echo; echo "## Head unit identity"
    grep -a -m1 -oE 'headUnitMake=[^,]*,[^,]*|headUnitModel=[^,]*|headUnitSoftwareVersion=[^,]*|headUnitProtocolVersion=[^,]*' "$last" | sort -u
    echo; echo "## Display / video"
    grep -a -m1 -oE 'displayDpi=[0-9]+, displayDimensions=Point\([0-9, ]+\)' "$last"
    grep -a -oE 'codecW:[0-9]+ codecH:[0-9]+ dispW:[0-9]+ dispH:[0-9]+ .* fps:[0-9]+' "$last" | sed 's/ bounds.*dpi/ dpi/' | sort -u
    echo; echo "## Sensors (Android Auto ids: 2 speed, 6 parking brake, 7 gear [100 D, 101 P, 102 R], 9 night, 11 driving restrictions; 10/17 unconfirmed)"
    grep -a -m1 -oE 'Supported sensors: \[[0-9, ]+\]' "$last"
    cat "$OUT"/snapshots/*.txt | grep -aoE 'CarSensorEvent\[type:[0-9a-f]+timestamp:[0-9]+ (float values: [^b]*)?(byte values: [-0-9 ]+)?' \
      | sed -E 's/timestamp:[0-9]+//' | sort | uniq -c | sort -k2
    echo; echo "## Input"
    grep -a -m1 -oE 'Supported keys: \[[0-9, ]+\]' "$last"
    grep -a -m1 -oE 'touchscreenType: [0-9]+|hasRotaryController: [a-z]+|hasSearchButton: [a-z]+|hasDpad: [a-z]+' "$last" | sort -u
    grep -aoE 'KEYCODE_[A-Z_0-9]+' "$OUT/android-auto-log.txt" "$OUT"/snapshots/*.txt 2>/dev/null | sed 's/^[^:]*://' | sort | uniq -c | sort -rn
    echo; echo "## Audio"
    grep -aoE 'AUDIO_STREAM_[A-Z_]+|sampleRate=[0-9]+' "$last" | sort | uniq -c
    echo; echo "## Navigation / location"
    grep -aoE 'GH\.(GhNav[A-Za-z]*|NavClientProxy|[A-Za-z]*Location[A-Za-z]*)' "$OUT/android-auto-log.txt" | sort | uniq -c | sort -rn | head
  fi
  echo; echo "## Radios"
  echo "bluetooth matches: $(wc -l < "$OUT/bt-devices.txt"), wifi candidates: $(wc -l < "$OUT/wifi-car.txt")"
} > "$S"
say "done: $OUT"
cat "$S"
