# Generation I Pokédex Android App

<p align="center">
  <img src="assets/icon/app_icon.jpg" alt="App icon" width="160" style="border-radius: 24px;">
</p>

Developed with the help of **PokeAPI.co**'s public API

## Development Setup

1. Install Flutter and Android Studio.
2. Select standard installation for Android Studio.
3. Clone the repository and open it
4. Install dependencies:

```bash
flutter pub get
```

## Run and Debugging

Connect your Android phone with a USB cable, enable **USB debugging** in its Developer options, and allow the USB debugging prompt on the phone. Then run:

```bash
flutter devices
flutter run
```

If Flutter shows any setup issues, run:

```bash
flutter doctor
```

If `flutter run` builds and installs the app but then reports
`Error waiting for a debug connection: The log reader stopped unexpectedly`,
restart the Android Debug Bridge (ADB) and run the app again:

```bash
adb kill-server
adb start-server
flutter run
```
