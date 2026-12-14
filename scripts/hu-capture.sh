#!/usr/bin/env bash
# Passive head unit identification. Read-only: nothing is sent to or changed in the car.
#
# Setup: phone with USB debugging -> USB cable -> this laptop.
#        Same phone connected to the car via wireless Android Auto (Bluetooth + Wi-Fi).
#        Laptop near the car, car on.
#
# Usage: scripts/hu-capture.sh [seconds=120] [car-name-filter=Chery|Tiggo|CAOA]
# Output: captures/<timestamp>/ (gitignored: may contain personal data, review before sharing)
set -u
export LC_ALL=C
SECS=${1:-120}
FILTER=${2:-'Chery|Tiggo|CAOA|Lion'}
OUT="$(dirname "$0")/../captures/$(date +%Y%m%d-%H%M%S)"
mkdir -p "$OUT"
say(){ echo "[hu-capture] $*"; }

# 1. Phone (Android Auto logs: the head unit announces make/model/software to the phone)
if adb get-state >/dev/null 2>&1; then
  say "phone: $(adb shell getprop ro.product.model | tr -d '\r'), Android $(adb shell getprop ro.build.version.release | tr -d '\r')"
  adb shell dumpsys package com.google.android.projection.gearhead | grep -m1 versionName > "$OUT/android-auto-version.txt"
  START=$(adb shell date '+%m-%d %H:%M:%S.000' | tr -d '\r')
  say "logging ${SECS}s. NOW connect (or reconnect) Android Auto in the car..."
  timeout "$SECS" adb logcat -v time -T "$START" 2>/dev/null \
    | grep -aiE 'head.?unit|hu_?(make|model|sw)|CarInfo|vehicle.?(make|model)|manufacturer=|softwareBuild|softwareVersion|ServiceDiscovery|bluetooth.*(name|address)' \
    > "$OUT/android-auto-log.txt"
  say "android auto lines captured: $(wc -l < "$OUT/android-auto-log.txt")"
  adb shell dumpsys activity service com.google.android.projection.gearhead 2>/dev/null \
    | grep -aiE 'make|model|manufacturer|headunit|software|year' | head -50 > "$OUT/android-auto-dumpsys.txt"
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
say "bluetooth matches: $(wc -l < "$OUT/bt-devices.txt")"

# 3. Wi-Fi (passive list of visible networks)
nmcli -f SSID,BSSID,CHAN,FREQ,SIGNAL,SECURITY dev wifi list --rescan yes > "$OUT/wifi-all.txt" 2>/dev/null
grep -iE "$FILTER|DIRECT|CarPlay|AndroidAuto" "$OUT/wifi-all.txt" > "$OUT/wifi-car.txt"
say "wifi candidate networks: $(wc -l < "$OUT/wifi-car.txt")"

# 4. Vendor lookup (OUI = first 3 bytes of the MAC), offline if ieee-data is present
OUIDB=$(ls /usr/share/ieee-data/oui.txt /var/lib/ieee-data/oui.txt 2>/dev/null | head -1)
grep -ohE '([0-9A-F]{2}:){5}[0-9A-F]{2}' "$OUT"/bt-devices.txt "$OUT"/wifi-car.txt 2>/dev/null | sort -u | while read -r m; do
  p=$(echo "$m" | cut -d: -f1-3 | tr -d :)
  v=$([ -n "$OUIDB" ] && grep -m1 "^$p" "$OUIDB" | cut -f3-)
  echo "$m -> ${v:-lookup $p manually (random/locally administered MACs have no vendor)}"
done > "$OUT/vendors.txt"
say "done: $OUT"
cat "$OUT/vendors.txt"
