# PS App CI Edition (Android)

Native **Flutter Android** PlayStation companion application styled after the official PlayStation App in **Côte d'Ivoire flag colors** (Orange `#FF8200` · White `#FFFFFF` · Green `#009E60`).

## Download APK (Android)

- **[Download PS-App-CI-Edition.apk (v1.1.0 · 19.0 MB · arm64-v8a)](https://github.com/idbaliams/ps-app-ci-edition/raw/main/releases/PS-App-CI-Edition.apk)**

## What's New in v1.1.0

- **Custom Côte d'Ivoire PS App Launcher Icon:** Adaptive & high-density Android icon featuring the white PS-style emblem glowing in Côte d'Ivoire Orange & Green with a tri-color DualSense lightbar arc.
- **Official PlayStation App Layout in CI Flag Colors:**
  - Top bar with your live PSN Avatar, Online ID, Trophy Level, and quick circular **Friends**, **Parties/Messages**, and **PSN & Console Link** buttons above a glowing Orange-White-Green DualSense lightbar.
  - Exact 5 official bottom tabs: **Play**, **Explore**, **PS Store**, **Library**, and **Search**.
  - Horizontal **Recently Played** game carousel with Game Hub sheet.
- **1-Tap Download to Console (PS Web Library):** Launch Sony's official Web Library (`library.playstation.com`) and Regional PS Store directly from every game in your Library, Play screen, and Store sheets.

## Core Features

- **Real PSN Account Sync (NPSSO)** — Sync live PSN Online ID, avatar, Trophy Level (Platinum/Gold/Silver/Bronze), played PS5/PS4 games, and online PSN Friends safely without entering your PSN password.
- **Native Wi-Fi Console Discovery & Wake (LAN)** — Discover PS5 (`UDP 9302`) and PS4 (`UDP 987`) consoles on your Wi-Fi network and wake them from Rest Mode.
- **PS Store · CI Edition (FCFA / EUR / USD)** — Compare PS5/PS4 games, PS Plus plans, and FR/US PSN Gift Cards in FCFA (XOF), EUR, and USD.

## Build from Source

```bash
flutter pub get
flutter build apk --release --target-platform android-arm64
```
