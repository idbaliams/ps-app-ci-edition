# PS App CI Edition (Android)

Native **Flutter Android** PlayStation companion application tailored for gamers in **Côte d'Ivoire**.

## Features

- **Real PSN Account Sync (NPSSO)** — Sign in directly on Sony's official site in your browser (never enter your password in the app), paste your NPSSO session code, and pull your live PSN Online ID, avatar, Trophy Level (Platinum/Gold/Silver/Bronze), played PS5/PS4 games with trophy completion percentages, and real PSN Friends list & online status.
- **Native Wi-Fi Console Discovery & Wake (LAN)** — Scans your local Wi-Fi network using PlayStation's UDP Device Discovery Protocol (`9302` for PS5, `987` for PS4) to detect consoles, check Awake / Rest Mode status, and send Rest Mode Wake-Up packets.
- **PS Store · CI Edition (FCFA / EUR / USD)** — Browse PS5 & PS4 games, PlayStation Plus plans, and France/USA PSN Gift Cards with live FCFA (XOF), EUR, and USD comparisons.
- **Game Library & Wishlist** — View real synced PSN Trophy Titles alongside your personal game progress & Wishlist tracker.
- **Explore & CI Parties** — PlayStation Côte d'Ivoire guides, Abidjan tournament updates, and Côte d'Ivoire squad Parties with chat.

## Download APK

Download the latest signed release APK from the **[Releases](https://github.com/idbaliams/ps-app-ci-edition/releases)** page (`PS-App-CI-Edition.apk`) and install it directly on Android.

## Build from Source

```bash
flutter pub get
flutter build apk --release
```
