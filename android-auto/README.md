# TiggoOS for Android Auto

Phone app projected on the factory head unit through Android Auto (Car App Library templates).
Read-only: shows the vehicle data Android Auto exposes to apps (model, speed, fuel, odometer, day/night).
No firmware change, nothing sent to the car.

## Build

```sh
export JAVA_HOME=/path/to/jdk-17 ANDROID_HOME=~/Android/Sdk
./gradlew assembleDebug        # app/build/outputs/apk/debug/app-debug.apk
adb install -r app/build/outputs/apk/debug/app-debug.apk
```

## Show it in the car (developer mode, sideloaded app)

1. Phone: Settings > Apps > Android Auto > Additional settings in the app (or open Android Auto settings).
2. Scroll to "Version" and tap it ~10 times, accept developer mode.
3. Top-right menu > Developer settings > enable "Unknown sources".
4. Connect to the car: TiggoOS appears in the Android Auto launcher.

Desk testing without the car: Android Auto Desktop Head Unit (SDK Manager > SDK Tools > "Android Auto Desktop Head Unit Emulator").

## Notes

- Category: IOT (development). Publishing on Google Play requires an approved category and review.
- Host validator allows all hosts in this development build; restrict it before any release.
- What each field shows on the Tiggo 5X Pro is still to be tested ("not provided by this car" is a valid result).

## Assistant (optional)
The app can be paired with a self-hosted voice assistant on your own network and act as its car screen and
car-data agent. See [docs/assistant-protocol.md](../docs/assistant-protocol.md).
