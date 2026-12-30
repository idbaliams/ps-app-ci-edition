import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'IvoryPlay CI'**
  String get appTitle;

  /// No description provided for @unofficialTag.
  ///
  /// In en, this message translates to:
  /// **'Unofficial Community App'**
  String get unofficialTag;

  /// No description provided for @unofficialDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'IvoryPlay CI is an independent, unofficial companion app built for console gamers in Côte d\'Ivoire. It is not affiliated with, endorsed by, or connected to Sony Interactive Entertainment or PlayStation.'**
  String get unofficialDisclaimer;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get tabHome;

  /// No description provided for @tabGuides.
  ///
  /// In en, this message translates to:
  /// **'Guides'**
  String get tabGuides;

  /// No description provided for @tabStore.
  ///
  /// In en, this message translates to:
  /// **'Prices CI'**
  String get tabStore;

  /// No description provided for @tabLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get tabLibrary;

  /// No description provided for @tabSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get tabSearch;

  /// No description provided for @consoleControlHub.
  ///
  /// In en, this message translates to:
  /// **'PS5 Control Hub'**
  String get consoleControlHub;

  /// No description provided for @remotePlayNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Full Controller & Screen Streaming'**
  String get remotePlayNoticeTitle;

  /// No description provided for @remotePlayNoticeBody.
  ///
  /// In en, this message translates to:
  /// **'Remote screen streaming and full DualSense control run through a dedicated companion app (PS Remote Play, Chiaki-ng, or PXPlay) launched in 1 tap from IvoryPlay CI.'**
  String get remotePlayNoticeBody;

  /// No description provided for @wakeConsole.
  ///
  /// In en, this message translates to:
  /// **'Wake Console'**
  String get wakeConsole;

  /// No description provided for @wakeShort.
  ///
  /// In en, this message translates to:
  /// **'Wake'**
  String get wakeShort;

  /// No description provided for @wakingConsole.
  ///
  /// In en, this message translates to:
  /// **'Waking...'**
  String get wakingConsole;

  /// No description provided for @scanWifi.
  ///
  /// In en, this message translates to:
  /// **'Scan Wi-Fi'**
  String get scanWifi;

  /// No description provided for @scanning.
  ///
  /// In en, this message translates to:
  /// **'Scanning...'**
  String get scanning;

  /// No description provided for @downloadToConsole.
  ///
  /// In en, this message translates to:
  /// **'Download to Console'**
  String get downloadToConsole;

  /// No description provided for @officialWebLibrary.
  ///
  /// In en, this message translates to:
  /// **'Official Web Library'**
  String get officialWebLibrary;

  /// No description provided for @remoteControlSub.
  ///
  /// In en, this message translates to:
  /// **'Wake & Remote Play'**
  String get remoteControlSub;

  /// No description provided for @trophiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Trophies'**
  String get trophiesTitle;

  /// No description provided for @trophiesTotalCount.
  ///
  /// In en, this message translates to:
  /// **'{count} total'**
  String trophiesTotalCount(int count);

  /// No description provided for @localTrackerBadge.
  ///
  /// In en, this message translates to:
  /// **'LOCAL TRACKER'**
  String get localTrackerBadge;

  /// No description provided for @myTrackedGames.
  ///
  /// In en, this message translates to:
  /// **'Recently Tracked'**
  String get myTrackedGames;

  /// No description provided for @popularInCi.
  ///
  /// In en, this message translates to:
  /// **'Popular in Côte d\'Ivoire'**
  String get popularInCi;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Gamer Profile'**
  String get editProfile;

  /// No description provided for @gamerTag.
  ///
  /// In en, this message translates to:
  /// **'Gamer Tag / Online ID'**
  String get gamerTag;

  /// No description provided for @consoleModel.
  ///
  /// In en, this message translates to:
  /// **'Console Model'**
  String get consoleModel;

  /// No description provided for @storeRegion.
  ///
  /// In en, this message translates to:
  /// **'Store Region'**
  String get storeRegion;

  /// No description provided for @cityCi.
  ///
  /// In en, this message translates to:
  /// **'City (Côte d\'Ivoire)'**
  String get cityCi;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @pricesTitle.
  ///
  /// In en, this message translates to:
  /// **'Store Prices · CI'**
  String get pricesTitle;

  /// No description provided for @pricesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'MSRP FR & US reference prices in FCFA (XOF)'**
  String get pricesSubtitle;

  /// No description provided for @lastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Catalog updated: {date}'**
  String lastUpdated(String date);

  /// No description provided for @refreshCatalog.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refreshCatalog;

  /// No description provided for @catAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get catAll;

  /// No description provided for @catGames.
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get catGames;

  /// No description provided for @catSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get catSubscriptions;

  /// No description provided for @catCards.
  ///
  /// In en, this message translates to:
  /// **'Gift Cards'**
  String get catCards;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search games, gift cards, guides...'**
  String get searchHint;

  /// No description provided for @openOfficialStore.
  ///
  /// In en, this message translates to:
  /// **'Open Official Store ({region})'**
  String openOfficialStore(String region);

  /// No description provided for @statusPlaying.
  ///
  /// In en, this message translates to:
  /// **'Playing'**
  String get statusPlaying;

  /// No description provided for @statusOwned.
  ///
  /// In en, this message translates to:
  /// **'Owned'**
  String get statusOwned;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusWishlist.
  ///
  /// In en, this message translates to:
  /// **'Wishlist'**
  String get statusWishlist;

  /// No description provided for @libraryTitle.
  ///
  /// In en, this message translates to:
  /// **'My Game Library'**
  String get libraryTitle;

  /// No description provided for @libraryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No games in this section yet. Add games from Prices CI to track playtime & trophies.'**
  String get libraryEmpty;

  /// No description provided for @browsePrices.
  ///
  /// In en, this message translates to:
  /// **'Browse Prices CI'**
  String get browsePrices;

  /// No description provided for @guidesTitle.
  ///
  /// In en, this message translates to:
  /// **'Guides & Official News'**
  String get guidesTitle;

  /// No description provided for @guidesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Verified tips for Côte d\'Ivoire console gamers — no fake events.'**
  String get guidesSubtitle;

  /// No description provided for @officialPsBlog.
  ///
  /// In en, this message translates to:
  /// **'Open Official PlayStation Blog'**
  String get officialPsBlog;

  /// No description provided for @officialPsBlogSub.
  ///
  /// In en, this message translates to:
  /// **'Read real official announcements & monthly releases'**
  String get officialPsBlogSub;

  /// No description provided for @readGuide.
  ///
  /// In en, this message translates to:
  /// **'Read Guide'**
  String get readGuide;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @noConsoleFound.
  ///
  /// In en, this message translates to:
  /// **'No Console Detected Yet'**
  String get noConsoleFound;

  /// No description provided for @scanPrompt.
  ///
  /// In en, this message translates to:
  /// **'Connect your phone and PS5/PS4 to the same Wi-Fi, then tap Scan Wi-Fi.'**
  String get scanPrompt;

  /// No description provided for @consoleStatusAwake.
  ///
  /// In en, this message translates to:
  /// **'Awake / Online'**
  String get consoleStatusAwake;

  /// No description provided for @consoleStatusStandby.
  ///
  /// In en, this message translates to:
  /// **'Rest Mode'**
  String get consoleStatusStandby;

  /// No description provided for @consoleStatusManual.
  ///
  /// In en, this message translates to:
  /// **'Saved manually (tap Scan)'**
  String get consoleStatusManual;

  /// No description provided for @consoleRunningApp.
  ///
  /// In en, this message translates to:
  /// **'Running: {app}'**
  String consoleRunningApp(String app);

  /// No description provided for @wakeSentMsg.
  ///
  /// In en, this message translates to:
  /// **'Wake-Up signal sent to {name} ({ip}).'**
  String wakeSentMsg(String name, String ip);

  /// No description provided for @wakeInvalidKeyMsg.
  ///
  /// In en, this message translates to:
  /// **'Missing or invalid Wake key (enter your 8-char hex regist_key in Advanced Settings, or wake directly inside Chiaki-ng).'**
  String get wakeInvalidKeyMsg;

  /// No description provided for @wakeNetworkErrorMsg.
  ///
  /// In en, this message translates to:
  /// **'Could not reach console on Wi-Fi: {error}'**
  String wakeNetworkErrorMsg(String error);

  /// No description provided for @remoteChiakiSub.
  ///
  /// In en, this message translates to:
  /// **'Free & open-source PS5/PS4 controller + 1080p stream (works in CI)'**
  String get remoteChiakiSub;

  /// No description provided for @remoteChiakiBadge.
  ///
  /// In en, this message translates to:
  /// **'Recommended · Free'**
  String get remoteChiakiBadge;

  /// No description provided for @remotePxplaySub.
  ///
  /// In en, this message translates to:
  /// **'Third-party PS5 DualSense & touchscreen remote controller'**
  String get remotePxplaySub;

  /// No description provided for @remotePxplayBadge.
  ///
  /// In en, this message translates to:
  /// **'Pro Remote'**
  String get remotePxplayBadge;

  /// No description provided for @remoteSonySub.
  ///
  /// In en, this message translates to:
  /// **'Official Sony Remote Play client (if installed on your device)'**
  String get remoteSonySub;

  /// No description provided for @remoteSonyBadge.
  ///
  /// In en, this message translates to:
  /// **'Official Sony'**
  String get remoteSonyBadge;

  /// No description provided for @advancedSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Advanced Settings (Optional)'**
  String get advancedSettingsTitle;

  /// No description provided for @advancedSettingsSub.
  ///
  /// In en, this message translates to:
  /// **'Manual console IP & encrypted 8-char hex Wake key'**
  String get advancedSettingsSub;

  /// No description provided for @advancedHexExplain.
  ///
  /// In en, this message translates to:
  /// **'Waking a PS5/PS4 over LAN requires your console registration key (up to 8 hexadecimal characters, e.g. from Chiaki-ng\'s regist_key). It is encrypted on-device with Android Keystore. If you don\'t have this key, simply wake your console directly inside Chiaki-ng.'**
  String get advancedHexExplain;

  /// No description provided for @consoleIpLabel.
  ///
  /// In en, this message translates to:
  /// **'Console IP Address (e.g. 192.168.1.45)'**
  String get consoleIpLabel;

  /// No description provided for @consoleNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Console Label (optional)'**
  String get consoleNameLabel;

  /// No description provided for @wakeCredLabel.
  ///
  /// In en, this message translates to:
  /// **'Encrypted Wake Key (max 8 hex chars)'**
  String get wakeCredLabel;

  /// No description provided for @fieldConsoleType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get fieldConsoleType;

  /// No description provided for @fieldStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get fieldStatus;

  /// No description provided for @fieldHours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get fieldHours;

  /// No description provided for @fieldTrophies.
  ///
  /// In en, this message translates to:
  /// **'Trophies (/{total})'**
  String fieldTrophies(int total);

  /// No description provided for @fieldPlatinum.
  ///
  /// In en, this message translates to:
  /// **'Platinum Unlocked'**
  String get fieldPlatinum;

  /// No description provided for @fieldSessionTitle.
  ///
  /// In en, this message translates to:
  /// **'Session Title'**
  String get fieldSessionTitle;

  /// No description provided for @fieldGame.
  ///
  /// In en, this message translates to:
  /// **'Game'**
  String get fieldGame;

  /// No description provided for @fieldKickoff.
  ///
  /// In en, this message translates to:
  /// **'Kickoff / Time'**
  String get fieldKickoff;

  /// No description provided for @fieldPlatform.
  ///
  /// In en, this message translates to:
  /// **'Platform'**
  String get fieldPlatform;

  /// No description provided for @saveConsole.
  ///
  /// In en, this message translates to:
  /// **'Save Console'**
  String get saveConsole;

  /// No description provided for @probeIp.
  ///
  /// In en, this message translates to:
  /// **'Probe IP'**
  String get probeIp;

  /// No description provided for @installedBadge.
  ///
  /// In en, this message translates to:
  /// **'Installed'**
  String get installedBadge;

  /// No description provided for @launchBtn.
  ///
  /// In en, this message translates to:
  /// **'Launch'**
  String get launchBtn;

  /// No description provided for @getAppBtn.
  ///
  /// In en, this message translates to:
  /// **'Get App'**
  String get getAppBtn;

  /// No description provided for @chiakiHelperTitle.
  ///
  /// In en, this message translates to:
  /// **'Chiaki-ng Account ID Helper (Base64)'**
  String get chiakiHelperTitle;

  /// No description provided for @chiakiHelperSub.
  ///
  /// In en, this message translates to:
  /// **'Enter your numeric PSN Account ID if you need its Base64 value to pair Chiaki-ng with your PS5.'**
  String get chiakiHelperSub;

  /// No description provided for @numericIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Numeric Account ID (optional)'**
  String get numericIdLabel;

  /// No description provided for @copyBtn.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copyBtn;

  /// No description provided for @copiedMsg.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copiedMsg;

  /// No description provided for @setupChecklistTitle.
  ///
  /// In en, this message translates to:
  /// **'PS5 One-Time Setup Checklist'**
  String get setupChecklistTitle;

  /// No description provided for @step1.
  ///
  /// In en, this message translates to:
  /// **'On PS5: Settings > System > Remote Play > Enable Remote Play.'**
  String get step1;

  /// No description provided for @step2.
  ///
  /// In en, this message translates to:
  /// **'On PS5: Settings > System > Power Saving > Rest Mode > Enable \"Stay Connected to the Internet\" and \"Enable Turning On PS5 from Network\".'**
  String get step2;

  /// No description provided for @step3.
  ///
  /// In en, this message translates to:
  /// **'Install PS Remote Play (or free open-source Chiaki-ng), then tap Launch above for full DualSense control & screen streaming.'**
  String get step3;

  /// No description provided for @squadsTitle.
  ///
  /// In en, this message translates to:
  /// **'My Squad Notes & Lobbies'**
  String get squadsTitle;

  /// No description provided for @squadsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Create your own local Côte d\'Ivoire squad plan (game, city, kickoff time) and share it with friends.'**
  String get squadsEmpty;

  /// No description provided for @newSquad.
  ///
  /// In en, this message translates to:
  /// **'New Squad'**
  String get newSquad;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About IvoryPlay CI'**
  String get aboutTitle;

  /// No description provided for @securityNote.
  ///
  /// In en, this message translates to:
  /// **'Privacy & Security: IvoryPlay CI never asks for your PlayStation password or NPSSO session cookies. Sensitive console settings are encrypted with Android Keystore and Android cloud backup is disabled.'**
  String get securityNote;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
