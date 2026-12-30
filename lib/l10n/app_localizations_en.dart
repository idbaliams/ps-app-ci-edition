// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'IvoryPlay CI';

  @override
  String get unofficialTag => 'Unofficial Community App';

  @override
  String get unofficialDisclaimer =>
      'IvoryPlay CI is an independent, unofficial companion app built for console gamers in Côte d\'Ivoire. It is not affiliated with, endorsed by, or connected to Sony Interactive Entertainment or PlayStation.';

  @override
  String get tabHome => 'Play';

  @override
  String get tabGuides => 'Guides';

  @override
  String get tabStore => 'Prices CI';

  @override
  String get tabLibrary => 'Library';

  @override
  String get tabSearch => 'Search';

  @override
  String get consoleControlHub => 'PS5 Control Hub';

  @override
  String get remotePlayNoticeTitle => 'Full Controller & Screen Streaming';

  @override
  String get remotePlayNoticeBody =>
      'Remote screen streaming and full DualSense control run through a dedicated companion app (PS Remote Play, Chiaki-ng, or PXPlay) launched in 1 tap from IvoryPlay CI.';

  @override
  String get wakeConsole => 'Wake Console';

  @override
  String get wakeShort => 'Wake';

  @override
  String get wakingConsole => 'Waking...';

  @override
  String get scanWifi => 'Scan Wi-Fi';

  @override
  String get scanning => 'Scanning...';

  @override
  String get downloadToConsole => 'Download to Console';

  @override
  String get officialWebLibrary => 'Official Web Library';

  @override
  String get remoteControlSub => 'Wake & Remote Play';

  @override
  String get trophiesTitle => 'Trophies';

  @override
  String trophiesTotalCount(int count) {
    return '$count total';
  }

  @override
  String get localTrackerBadge => 'LOCAL TRACKER';

  @override
  String get myTrackedGames => 'Recently Tracked';

  @override
  String get popularInCi => 'Popular in Côte d\'Ivoire';

  @override
  String get viewAll => 'View All';

  @override
  String get editProfile => 'Edit Gamer Profile';

  @override
  String get gamerTag => 'Gamer Tag / Online ID';

  @override
  String get consoleModel => 'Console Model';

  @override
  String get storeRegion => 'Store Region';

  @override
  String get cityCi => 'City (Côte d\'Ivoire)';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get language => 'Language';

  @override
  String get pricesTitle => 'Store Prices · CI';

  @override
  String get pricesSubtitle => 'MSRP FR & US reference prices in FCFA (XOF)';

  @override
  String lastUpdated(String date) {
    return 'Catalog updated: $date';
  }

  @override
  String get refreshCatalog => 'Refresh';

  @override
  String get catAll => 'All';

  @override
  String get catGames => 'Games';

  @override
  String get catSubscriptions => 'Subscriptions';

  @override
  String get catCards => 'Gift Cards';

  @override
  String get searchHint => 'Search games, gift cards, guides...';

  @override
  String openOfficialStore(String region) {
    return 'Open Official Store ($region)';
  }

  @override
  String get statusPlaying => 'Playing';

  @override
  String get statusOwned => 'Owned';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusWishlist => 'Wishlist';

  @override
  String get libraryTitle => 'My Game Library';

  @override
  String get libraryEmpty =>
      'No games in this section yet. Add games from Prices CI to track playtime & trophies.';

  @override
  String get browsePrices => 'Browse Prices CI';

  @override
  String get guidesTitle => 'Guides & Official News';

  @override
  String get guidesSubtitle =>
      'Verified tips for Côte d\'Ivoire console gamers — no fake events.';

  @override
  String get officialPsBlog => 'Open Official PlayStation Blog';

  @override
  String get officialPsBlogSub =>
      'Read real official announcements & monthly releases';

  @override
  String get readGuide => 'Read Guide';

  @override
  String get done => 'Done';

  @override
  String get noConsoleFound => 'No Console Detected Yet';

  @override
  String get scanPrompt =>
      'Connect your phone and PS5/PS4 to the same Wi-Fi, then tap Scan Wi-Fi.';

  @override
  String get consoleStatusAwake => 'Awake / Online';

  @override
  String get consoleStatusStandby => 'Rest Mode';

  @override
  String get consoleStatusManual => 'Saved manually (tap Scan)';

  @override
  String consoleRunningApp(String app) {
    return 'Running: $app';
  }

  @override
  String wakeSentMsg(String name, String ip) {
    return 'Wake-Up signal sent to $name ($ip).';
  }

  @override
  String get wakeInvalidKeyMsg =>
      'Missing or invalid Wake key (enter your 8-char hex regist_key in Advanced Settings, or wake directly inside Chiaki-ng).';

  @override
  String wakeNetworkErrorMsg(String error) {
    return 'Could not reach console on Wi-Fi: $error';
  }

  @override
  String get remoteChiakiSub =>
      'Free & open-source PS5/PS4 controller + 1080p stream (works in CI)';

  @override
  String get remoteChiakiBadge => 'Recommended · Free';

  @override
  String get remotePxplaySub =>
      'Third-party PS5 DualSense & touchscreen remote controller';

  @override
  String get remotePxplayBadge => 'Pro Remote';

  @override
  String get remoteSonySub =>
      'Official Sony Remote Play client (if installed on your device)';

  @override
  String get remoteSonyBadge => 'Official Sony';

  @override
  String get advancedSettingsTitle => 'Advanced Settings (Optional)';

  @override
  String get advancedSettingsSub =>
      'Manual console IP & encrypted 8-char hex Wake key';

  @override
  String get advancedHexExplain =>
      'Waking a PS5/PS4 over LAN requires your console registration key (up to 8 hexadecimal characters, e.g. from Chiaki-ng\'s regist_key). It is encrypted on-device with Android Keystore. If you don\'t have this key, simply wake your console directly inside Chiaki-ng.';

  @override
  String get consoleIpLabel => 'Console IP Address (e.g. 192.168.1.45)';

  @override
  String get consoleNameLabel => 'Console Label (optional)';

  @override
  String get wakeCredLabel => 'Encrypted Wake Key (max 8 hex chars)';

  @override
  String get fieldConsoleType => 'Type';

  @override
  String get fieldStatus => 'Status';

  @override
  String get fieldHours => 'Hours';

  @override
  String fieldTrophies(int total) {
    return 'Trophies (/$total)';
  }

  @override
  String get fieldPlatinum => 'Platinum Unlocked';

  @override
  String get fieldSessionTitle => 'Session Title';

  @override
  String get fieldGame => 'Game';

  @override
  String get fieldKickoff => 'Kickoff / Time';

  @override
  String get fieldPlatform => 'Platform';

  @override
  String get saveConsole => 'Save Console';

  @override
  String get probeIp => 'Probe IP';

  @override
  String get installedBadge => 'Installed';

  @override
  String get launchBtn => 'Launch';

  @override
  String get getAppBtn => 'Get App';

  @override
  String get chiakiHelperTitle => 'Chiaki-ng Account ID Helper (Base64)';

  @override
  String get chiakiHelperSub =>
      'Enter your numeric PSN Account ID if you need its Base64 value to pair Chiaki-ng with your PS5.';

  @override
  String get numericIdLabel => 'Numeric Account ID (optional)';

  @override
  String get copyBtn => 'Copy';

  @override
  String get copiedMsg => 'Copied to clipboard';

  @override
  String get setupChecklistTitle => 'PS5 One-Time Setup Checklist';

  @override
  String get step1 =>
      'On PS5: Settings > System > Remote Play > Enable Remote Play.';

  @override
  String get step2 =>
      'On PS5: Settings > System > Power Saving > Rest Mode > Enable \"Stay Connected to the Internet\" and \"Enable Turning On PS5 from Network\".';

  @override
  String get step3 =>
      'Install PS Remote Play (or free open-source Chiaki-ng), then tap Launch above for full DualSense control & screen streaming.';

  @override
  String get squadsTitle => 'My Squad Notes & Lobbies';

  @override
  String get squadsEmpty =>
      'Create your own local Côte d\'Ivoire squad plan (game, city, kickoff time) and share it with friends.';

  @override
  String get newSquad => 'New Squad';

  @override
  String get aboutTitle => 'About IvoryPlay CI';

  @override
  String get securityNote =>
      'Privacy & Security: IvoryPlay CI never asks for your PlayStation password or NPSSO session cookies. Sensitive console settings are encrypted with Android Keystore and Android cloud backup is disabled.';
}
