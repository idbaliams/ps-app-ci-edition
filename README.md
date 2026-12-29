# PS App CI Edition (Android)

Native **Flutter Android** PlayStation companion application styled after the official PlayStation App in **Côte d'Ivoire flag colors** (Orange `#FF8200` · White `#FFFFFF` · Green `#009E60`).

## Download APK (Android)

- **[Download PS-App-CI-Edition.apk (v1.2.0 · 19.1 MB · arm64-v8a)](https://github.com/idbaliams/ps-app-ci-edition/raw/main/releases/PS-App-CI-Edition.apk)**

## What's New in v1.2.0

- **PS5 Control Hub:** Dedicated console control screen accessible from the Play home screen and top-right controller button.
  - **Live PS5 Wi-Fi Status & Wake:** Discover your PS5 over Wi-Fi (`UDP 9302`), view Awake/Rest Mode & running game, and wake your PS5 with automatic re-probe confirmation.
  - **1-Tap Full PS5 Controller & Screen Stream Launcher:** Detects and launches **Chiaki-ng** (100% free & open-source, works in Côte d'Ivoire with no Play Store region lock), **PXPlay**, or **PS Remote Play** directly via native Android intents — or opens the official download link if not installed yet.
  - **Automatic Chiaki-ng Base64 Account ID Converter:** Automatically computes your 8-byte little-endian Base64 PSN Account ID from your synced PSN profile with 1-tap copy for instant PS5 pairing in Chiaki-ng.
  - **PS5 One-Time Setup Checklist & Remote Downloads:** Guided PS5 Rest Mode / Remote Play checklist + 1-tap access to Sony's official Web Library (`library.playstation.com`).

## Core Features

- **Official PlayStation App UI & Custom Côte d'Ivoire Launcher Icon** (`#FF8200` Orange · `#FFFFFF` White · `#009E60` Green) with DualSense tri-color lightbar and exact 5 tabs (**Play**, **Explore**, **PS Store**, **Library**, **Search**).
- **Real PSN Account Sync (NPSSO)** — Sync live PSN Online ID, avatar, Trophy Level, played PS5/PS4 games, and online PSN Friends without entering your PSN password.
- **PS Store · CI Edition (FCFA / EUR / USD)** — Compare PS5/PS4 games, PS Plus plans, and FR/US PSN Gift Cards in FCFA (XOF), EUR, and USD.

## Build from Source

```bash
flutter pub get
flutter build apk --release --target-platform android-arm64
```
