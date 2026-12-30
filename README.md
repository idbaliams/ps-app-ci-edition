# IvoryPlay CI (Android)

Independent, **unofficial** Flutter Android companion app built for console gamers in **Côte d'Ivoire** — styled in Côte d'Ivoire flag colors (`#FF8200` Orange · `#FFFFFF` White · `#009E60` Green) with full **French (`Français`)** and **English** support.

> **Disclaimer:** IvoryPlay CI is an independent, unofficial community companion app. It is not affiliated with, endorsed by, or connected to Sony Interactive Entertainment or PlayStation.

## Download Signed APKs (`v2.0.0` · `--split-per-abi`)

Choose the build that matches your device (all signed with a dedicated PKCS12 release keystore):

- **Modern 64-bit Android Phones (`arm64-v8a`, 23.9 MB — Recommended):**
  [Download IvoryPlay-CI-v2.0.0-arm64-v8a.apk](https://github.com/idbaliams/ps-app-ci-edition/raw/main/releases/IvoryPlay-CI-v2.0.0-arm64-v8a.apk)
- **32-bit Android Phones (`armeabi-v7a`, 21.7 MB):**
  [Download IvoryPlay-CI-v2.0.0-armeabi-v7a.apk](https://github.com/idbaliams/ps-app-ci-edition/raw/main/releases/IvoryPlay-CI-v2.0.0-armeabi-v7a.apk)
- **Android Emulators & x86_64 Devices (`x86_64`, 25.2 MB):**
  [Download IvoryPlay-CI-v2.0.0-x86_64.apk](https://github.com/idbaliams/ps-app-ci-edition/raw/main/releases/IvoryPlay-CI-v2.0.0-x86_64.apk)

## What Changed in v2.0.0 (Security, Compliance & Localization Audit)

1. **Multi-ABI Builds (`--split-per-abi`):** Separate release builds for `arm64-v8a`, `armeabi-v7a` (32-bit phones), and `x86_64` (emulators).
2. **Original Brand & Icon (`IvoryPlay CI`):** Custom Côte d'Ivoire ivory-wing controller icon (no Sony logos/trademarks), clean `ci.ivoryplay.companion` application ID, and visible unofficial disclaimer.
3. **Zero Unofficial Account Scraping / Zero NPSSO:** Removed all unofficial Sony OAuth credentials and NPSSO cookie prompts so user accounts are never placed at risk.
4. **Encrypted Storage & Backup Hardening:** Uses `flutter_secure_storage` (Android Keystore) for optional advanced LAN Wake credentials and enforces `android:allowBackup="false"` and `android:fullBackupContent="false"`.
5. **Real Release Signing:** Configured with `android/key.properties` (gitignored) and a dedicated PKCS12 release keystore instead of the debug key.
6. **Live Remote JSON Catalog (`data/catalog.json`):** FCFA/EUR/USD reference prices and bilingual guides update over the network with a visible `lastUpdated` date and offline cache fallback.
7. **Honest Content Only:** Removed all fictional events and fake starter lobbies; replaced with verified Côte d'Ivoire console guides + direct link to the official PlayStation Blog.
8. **Bilingual French & English (Flutter ARB):** Full `app_fr.arb` and `app_en.arb` translations with a 1-tap `FR / EN` toggle.
9. **Clear UX for Wake & Remote Play:** Advanced hex Wake settings tucked inside an expandable "Advanced Settings (Optional)" panel, and upfront transparency that full PS5 controller & screen streaming launches your installed **PS Remote Play**, **Chiaki-ng**, or **PXPlay** app in 1 tap.

## Build from Source

```bash
flutter pub get
flutter gen-l10n
flutter build apk --release --split-per-abi
```
