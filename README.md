# IvoryPlay CI (Android)

Independent, **unofficial** Flutter Android companion app built for console gamers in **Côte d'Ivoire** — styled in Côte d'Ivoire flag colors (`#FF8200` Orange · `#FFFFFF` White · `#009E60` Green) with full **French (`Français`)** and **English** support.

> **Disclaimer:** IvoryPlay CI is an independent, unofficial community companion app. It is not affiliated with, endorsed by, or connected to Sony Interactive Entertainment or PlayStation.

## Download Signed APKs (`--split-per-abi`)

Download the APK matching your device from **[GitHub Releases](https://github.com/idbaliams/ps-app-ci-edition/releases)**:

- `arm64-v8a` — Modern 64-bit Android phones (**Recommended**)
- `armeabi-v7a` — Older 32-bit Android phones
- `x86_64` — Android emulators & x86_64 devices

## What's New in v2.0.1

- **Fixed PS5/PS4 DDP Wake-Up Protocol:** Parses up to 8-character hexadecimal registration keys (`regist_key`) into the decimal `user-credential` expected by Sony DDP, sends `client-type:vr`, and surfaces a clear localized error if the key is missing or invalid instead of sending zeros.
- **Accurate Catalog (`data/catalog.json`):** Updated to **EA SPORTS FC™ 27**, set `discountPercent: 0` for all unverified promotions (honest MSRP reference prices only), and removed unsourced star ratings.
- **100% Bilingual FR / EN Localization (ARB):** Moved all remaining Wake messages, console states, Remote Play app descriptions, and modal labels into `app_fr.arb` and `app_en.arb`.
- **Persisted Currency & Strict Release Signing:** Selected currency (`XOF` / `EUR` / `USD`) persists across restarts; release builds fail fast if `android/key.properties` is missing instead of falling back to the debug key.
- **Clean Repository (No APKs in Git):** Removed APK binaries from git history moving forward and added `.github/workflows/release-apk.yml` to build and attach signed split APKs to GitHub Releases.

## Release Build & Signing Setup

Create `android/key.properties` locally (gitignored — never commit keystores):

```properties
storePassword=<YOUR_STORE_PASSWORD>
keyPassword=<YOUR_KEY_PASSWORD>
keyAlias=<YOUR_KEY_ALIAS>
storeFile=/path/to/ivoryplay-upload.jks
```

Then build split APKs:

```bash
flutter pub get
flutter gen-l10n
flutter test
flutter build apk --release --split-per-abi
```
