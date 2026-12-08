# Generation I Pokédex Android App

<p align="center">
  <img src="assets/icon/app_icon.jpg" alt="Pokédex app icon" width="160" style="border-radius: 24px;">
</p>

A Flutter Android Pokédex for browsing the original 151 Pokémon. Explore Pokémon details, save favorites, and continue browsing previously loaded data when offline.

## API Used

The app uses the public [PokéAPI](https://pokeapi.co/), including its [Pokémon endpoint](https://pokeapi.co/api/v2/pokemon?limit=151), to retrieve the Generation I Pokémon list and details.

## Features

- Browse the Generation I Pokémon list and open individual Pokémon detail pages.
- View Pokémon information and artwork on the detail page.
- Add and remove favorites, which are saved locally between sessions.
- Cache the Pokémon list and loaded details for offline use. When a request fails, saved data is shown where available, with an offline notice; cached details are marked in the app.
- Show loading and error states when fetching list or detail data.

## Team Contributions

| Member | Contributions |
| --- | --- |
| Celestino | GitHub management, PokéAPI integration, and offline caching |
| Bendoy | Favorites feature, Pokémon detail views, and user interface design |

## How to Run

### Requirements

- Flutter SDK
- Android Studio with an Android emulator, or an Android phone with USB debugging enabled

### Setup and launch

Clone the repository, install its dependencies, and launch the app:

```bash
git clone https://github.com/Jcob-CC/adtfinals_apk.git
cd adtfinals_apk
flutter pub get
flutter devices
flutter run
```

If Flutter reports setup problems, run:

```bash
flutter doctor
```

If `flutter run` installs the app but reports `Error waiting for a debug connection: The log reader stopped unexpectedly`, restart the Android Debug Bridge and try again:

```bash
adb kill-server
adb start-server
flutter run
```

## Screenshots

### Online browsing

| Pokémon list | Pokémon details |
| --- | --- |
| <img src="assets/screenshots/online-list.jpg" alt="Online Pokémon list" width="220"> | <img src="assets/screenshots/online-details.jpg" alt="Online Pokémon details" width="220"> |

### Favorites

<img src="assets/screenshots/favorites.jpg" alt="Favorites screen" width="220">

### Offline browsing

| Offline Pokémon list | Offline Pokémon details |
| --- | --- |
| <img src="assets/screenshots/offline-list.jpg" alt="Offline Pokémon list" width="220"> | <img src="assets/screenshots/offline-details.jpg" alt="Offline Pokémon details" width="220"> |

### Request errors

| Failed detail request | Failed list request |
| --- | --- |
| <img src="assets/screenshots/failed-details.jpg" alt="Failed Pokémon details request" width="220"> | <img src="assets/screenshots/failed-list.jpg" alt="Failed Pokémon list request" width="220"> |

The screenshots folder does not currently include a separate loading-state capture.
