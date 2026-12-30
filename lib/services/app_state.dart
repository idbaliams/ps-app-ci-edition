import 'dart:convert';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/ci_seed_data.dart';
import '../models/ps_models.dart';
import 'catalog_service.dart';
import 'console_discovery_service.dart';

class AppState extends ChangeNotifier {
  static const _kLocalProfile = 'ivoryplay_profile_v2';
  static const _kLocalLibrary = 'ivoryplay_library_v2';
  static const _kConsoles = 'ivoryplay_consoles_v2';
  static const _kSquads = 'ivoryplay_squads_v2';
  static const _kLocale = 'ivoryplay_locale_v2';
  static const _kCurrency = 'ivoryplay_currency_v2';
  static const _kSecureWakeCred = 'ivoryplay_secure_wake_cred_v2';

  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(),
  );

  bool initialized = false;
  bool scanningConsoles = false;
  bool refreshingCatalog = false;
  String? lastConsoleMessage;

  Locale locale = const Locale('fr');

  List<StoreItem> catalogItems = kFallbackCatalog;
  List<GuideArticle> guides = kFallbackGuides;
  String catalogLastUpdated = kFallbackLastUpdated;
  bool catalogIsLive = false;

  String gamerTag = 'IvoryPlayer_225';
  String consoleModel = 'PS5';
  String storeRegion = 'FR';
  String city = 'Abidjan';
  int trophyLevel = 1;
  int platinumCount = 0;
  int goldCount = 0;
  int silverCount = 0;
  int bronzeCount = 0;

  String _wakeCredential = '';
  String get wakeCredential => _wakeCredential;
  bool get hasWakeCredential => _wakeCredential.trim().isNotEmpty;

  List<LocalLibraryGame> library = [];
  List<DiscoveredConsole> consoles = [];
  List<SquadNote> squads = [];
  String currency = 'XOF'; // XOF | EUR | USD (persisted!)

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();

    final savedLang = prefs.getString(_kLocale);
    if (savedLang == 'en' || savedLang == 'fr') {
      locale = Locale(savedLang!);
    } else {
      final sysLang = PlatformDispatcher.instance.locale.languageCode;
      locale = sysLang == 'en' ? const Locale('en') : const Locale('fr');
    }

    final savedCurrency = prefs.getString(_kCurrency);
    if (savedCurrency == 'XOF' ||
        savedCurrency == 'EUR' ||
        savedCurrency == 'USD') {
      currency = savedCurrency!;
    }

    final cachedCatalog = await CatalogService.loadCachedOrFallback();
    catalogItems = cachedCatalog.items;
    guides = cachedCatalog.guides;
    catalogLastUpdated = cachedCatalog.lastUpdated;
    catalogIsLive = cachedCatalog.loadedFromNetwork;

    final rawProfile = prefs.getString(_kLocalProfile);
    if (rawProfile != null && rawProfile.isNotEmpty) {
      try {
        final j = jsonDecode(rawProfile) as Map<String, dynamic>;
        gamerTag = j['gamerTag'] as String? ?? gamerTag;
        consoleModel = j['consoleModel'] as String? ?? consoleModel;
        storeRegion = j['storeRegion'] as String? ?? storeRegion;
        city = j['city'] as String? ?? city;
        trophyLevel = (j['trophyLevel'] as num?)?.toInt() ?? trophyLevel;
        platinumCount = (j['platinumCount'] as num?)?.toInt() ?? platinumCount;
        goldCount = (j['goldCount'] as num?)?.toInt() ?? goldCount;
        silverCount = (j['silverCount'] as num?)?.toInt() ?? silverCount;
        bronzeCount = (j['bronzeCount'] as num?)?.toInt() ?? bronzeCount;
      } catch (_) {}
    }

    final rawLib = prefs.getString(_kLocalLibrary);
    if (rawLib != null && rawLib.isNotEmpty) {
      try {
        library = (jsonDecode(rawLib) as List)
            .map((e) => LocalLibraryGame.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {}
    }

    final rawConsoles = prefs.getString(_kConsoles);
    if (rawConsoles != null && rawConsoles.isNotEmpty) {
      try {
        consoles = (jsonDecode(rawConsoles) as List)
            .map((e) => DiscoveredConsole.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {}
    }

    final rawSquads = prefs.getString(_kSquads);
    if (rawSquads != null && rawSquads.isNotEmpty) {
      try {
        squads = (jsonDecode(rawSquads) as List)
            .map((e) => SquadNote.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {}
    }

    try {
      _wakeCredential =
          (await _secureStorage.read(key: _kSecureWakeCred)) ?? '';
    } catch (_) {
      _wakeCredential = '';
    }

    initialized = true;
    notifyListeners();

    refreshCatalog();
  }

  Future<void> setLocale(String langCode) async {
    locale = Locale(langCode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLocale, langCode);
    notifyListeners();
  }

  Future<void> setCurrency(String value) async {
    currency = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kCurrency, value);
    notifyListeners();
  }

  String formatStorePrice(StoreItem item) {
    final freeLabel = locale.languageCode == 'fr' ? 'Gratuit' : 'Free';
    if (item.priceXof <= 0) return freeLabel;
    if (currency == 'EUR') return '€${item.finalEur.toStringAsFixed(2)}';
    if (currency == 'USD') return '\$${item.finalUsd.toStringAsFixed(2)}';
    return formatFcfa(item.finalXof, freeLabel: freeLabel);
  }

  Future<bool> refreshCatalog() async {
    refreshingCatalog = true;
    notifyListeners();
    try {
      final live = await CatalogService.fetchLive();
      if (live != null) {
        catalogItems = live.items;
        guides = live.guides;
        catalogLastUpdated = live.lastUpdated;
        catalogIsLive = true;
        return true;
      }
      return false;
    } finally {
      refreshingCatalog = false;
      notifyListeners();
    }
  }

  Future<void> saveWakeCredential(String value) async {
    _wakeCredential = value.trim();
    try {
      if (_wakeCredential.isEmpty) {
        await _secureStorage.delete(key: _kSecureWakeCred);
      } else {
        await _secureStorage.write(
          key: _kSecureWakeCred,
          value: _wakeCredential,
        );
      }
    } catch (_) {}
    notifyListeners();
  }

  Future<void> updateProfile({
    required String gamerTag,
    required String consoleModel,
    required String storeRegion,
    required String city,
    required int trophyLevel,
    required int platinumCount,
    required int goldCount,
    required int silverCount,
    required int bronzeCount,
  }) async {
    this.gamerTag = gamerTag.trim().isNotEmpty ? gamerTag.trim() : this.gamerTag;
    this.consoleModel = consoleModel;
    this.storeRegion = storeRegion;
    this.city = city;
    this.trophyLevel = trophyLevel.clamp(1, 999);
    this.platinumCount = platinumCount.clamp(0, 99999);
    this.goldCount = goldCount.clamp(0, 99999);
    this.silverCount = silverCount.clamp(0, 99999);
    this.bronzeCount = bronzeCount.clamp(0, 99999);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kLocalProfile,
      jsonEncode({
        'gamerTag': this.gamerTag,
        'consoleModel': this.consoleModel,
        'storeRegion': this.storeRegion,
        'city': this.city,
        'trophyLevel': this.trophyLevel,
        'platinumCount': this.platinumCount,
        'goldCount': this.goldCount,
        'silverCount': this.silverCount,
        'bronzeCount': this.bronzeCount,
      }),
    );
    notifyListeners();
  }

  /* ─────────────────── LAN Console Discovery & Wake ─────────────────── */

  Future<int> scanForConsoles({String? directIp}) async {
    scanningConsoles = true;
    lastConsoleMessage = null;
    notifyListeners();
    try {
      final found = await ConsoleDiscoveryService.discoverConsoles(
        directIp: directIp,
      );
      if (found.isNotEmpty) {
        final byKey = <String, DiscoveredConsole>{
          for (final c in consoles) '${c.ip}:${c.port}': c,
        };
        for (final c in found) {
          byKey['${c.ip}:${c.port}'] = c;
        }
        consoles = byKey.values.toList();
        await _persistConsoles();
        lastConsoleMessage = locale.languageCode == 'fr'
            ? '${found.length} console(s) détectée(s) sur votre Wi-Fi !'
            : 'Found ${found.length} console(s) on your Wi-Fi!';
      } else {
        lastConsoleMessage = locale.languageCode == 'fr'
            ? 'Aucune console détectée. Vérifiez que téléphone et PS5/PS4 partagent le même Wi-Fi.'
            : 'No console detected. Make sure phone and PS5/PS4 share the same Wi-Fi.';
      }
      return found.length;
    } finally {
      scanningConsoles = false;
      notifyListeners();
    }
  }

  Future<WakeResult> wakeConsole(DiscoveredConsole console) async {
    final result = await ConsoleDiscoveryService.wakeConsole(
      console,
      userCredentialHex: _wakeCredential,
    );
    notifyListeners();
    return result;
  }

  Future<void> addManualConsole({
    required String ip,
    required String name,
    required String type,
  }) async {
    final port = type == 'PS4'
        ? ConsoleDiscoveryService.ps4Port
        : ConsoleDiscoveryService.ps5Port;
    final entry = DiscoveredConsole(
      ip: ip.trim(),
      hostId: 'manual-${ip.trim()}',
      hostName: name.trim().isNotEmpty ? name.trim() : '$type (${ip.trim()})',
      hostType: type,
      statusCode: 0,
      runningAppName: '',
      runningAppTitleId: '',
      systemVersion: '',
      port: port,
      lastSeenIso: DateTime.now().toIso8601String(),
    );
    consoles.removeWhere((c) => c.ip == entry.ip && c.port == entry.port);
    consoles.insert(0, entry);
    await _persistConsoles();
    notifyListeners();
  }

  Future<void> removeConsole(DiscoveredConsole console) async {
    consoles.removeWhere((c) => c.ip == console.ip && c.port == console.port);
    await _persistConsoles();
    notifyListeners();
  }

  Future<void> _persistConsoles() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kConsoles,
      jsonEncode(consoles.map((c) => c.toJson()).toList()),
    );
  }

  /* ─────────────────── Library & Local Squad Notes ─────────────────── */

  Future<void> upsertLibraryFromStore(StoreItem item, String status) async {
    final idx = library.indexWhere((g) => g.id == item.id);
    final existing = idx >= 0 ? library[idx] : null;
    final updated = LocalLibraryGame(
      id: item.id,
      title: item.title,
      platform: item.platforms.contains('PS5') ? 'PS5' : 'PS4',
      status: status,
      hoursPlayed: existing?.hoursPlayed ?? (status == 'playing' ? 1 : 0),
      trophiesEarned: existing?.trophiesEarned ?? 0,
      trophiesTotal: existing?.trophiesTotal ?? item.trophyCount,
      platinum: existing?.platinum ?? false,
      accentFrom: item.accentFrom,
      accentTo: item.accentTo,
      updatedAt: DateTime.now().toIso8601String(),
    );
    if (idx >= 0) {
      library[idx] = updated;
    } else {
      library.insert(0, updated);
    }
    await _persistLibrary();
    notifyListeners();
  }

  Future<void> saveLibraryEntry(LocalLibraryGame updated) async {
    final idx = library.indexWhere((g) => g.id == updated.id);
    if (idx >= 0) {
      library[idx] = updated;
    } else {
      library.insert(0, updated);
    }
    await _persistLibrary();
    notifyListeners();
  }

  Future<void> deleteLibraryEntry(String id) async {
    library.removeWhere((g) => g.id == id);
    await _persistLibrary();
    notifyListeners();
  }

  Future<void> _persistLibrary() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kLocalLibrary,
      jsonEncode(library.map((g) => g.toJson()).toList()),
    );
  }

  Future<void> addSquadNote({
    required String title,
    required String gameTitle,
    required String platform,
    required String city,
    required String schedule,
  }) async {
    squads.insert(
      0,
      SquadNote(
        id: 'sq-${DateTime.now().millisecondsSinceEpoch}',
        title: title.trim(),
        gameTitle: gameTitle.trim(),
        platform: platform,
        city: city,
        schedule: schedule.trim(),
        createdAt: DateTime.now().toIso8601String(),
      ),
    );
    await _persistSquads();
    notifyListeners();
  }

  Future<void> deleteSquadNote(String id) async {
    squads.removeWhere((s) => s.id == id);
    await _persistSquads();
    notifyListeners();
  }

  Future<void> _persistSquads() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kSquads,
      jsonEncode(squads.map((s) => s.toJson()).toList()),
    );
  }
}
