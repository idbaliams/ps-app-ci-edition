import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/ci_seed_data.dart';
import '../models/ps_models.dart';
import 'console_discovery_service.dart';
import 'psn_service.dart';

class AppState extends ChangeNotifier {
  static const _kPsnAccount = 'psn_account_v1';
  static const _kPsnTitles = 'psn_titles_v1';
  static const _kPsnFriends = 'psn_friends_v1';
  static const _kLocalProfile = 'local_profile_v1';
  static const _kLocalLibrary = 'local_library_v1';
  static const _kConsoles = 'discovered_consoles_v1';
  static const _kParties = 'ci_parties_v1';
  static const _kPartyChats = 'ci_party_chats_v1';

  bool initialized = false;
  bool syncingPsn = false;
  bool scanningConsoles = false;
  String? lastPsnError;
  String? lastConsoleMessage;

  PsnAccountData? psnAccount;
  List<PsnTrophyTitle> psnTitles = [];
  List<PsnFriend> psnFriends = [];

  // Local profile fallback when PSN isn't linked yet
  String localPsnId = 'AbidjanGamer_CI';
  String localConsole = 'PS5';
  String localStoreRegion = 'FR';
  String localCity = 'Abidjan';
  String localCurrentlyPlaying = 'EA SPORTS FC™ 26';

  List<LocalLibraryGame> localLibrary = [];
  List<DiscoveredConsole> consoles = [];
  List<CiParty> parties = [];
  Map<String, List<PartyChatMessage>> partyChats = {};

  String currency = 'XOF'; // XOF | EUR | USD

  String get activeOnlineId => psnAccount?.onlineId ?? localPsnId;
  bool get isPsnLinked => psnAccount != null;

  int get displayTrophyLevel => psnAccount?.trophyLevel ?? 112;
  int get displayPlatinum =>
      psnAccount?.platinum ??
      localLibrary.where((g) => g.platinum).length + 2;
  int get displayGold => psnAccount?.gold ?? 24;
  int get displaySilver => psnAccount?.silver ?? 76;
  int get displayBronze => psnAccount?.bronze ?? 218;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();

    final rawAccount = prefs.getString(_kPsnAccount);
    if (rawAccount != null && rawAccount.isNotEmpty) {
      try {
        psnAccount =
            PsnAccountData.fromJson(jsonDecode(rawAccount) as Map<String, dynamic>);
      } catch (_) {}
    }

    final rawTitles = prefs.getString(_kPsnTitles);
    if (rawTitles != null && rawTitles.isNotEmpty) {
      try {
        psnTitles = (jsonDecode(rawTitles) as List)
            .map((e) => PsnTrophyTitle.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {}
    }

    final rawFriends = prefs.getString(_kPsnFriends);
    if (rawFriends != null && rawFriends.isNotEmpty) {
      try {
        psnFriends = (jsonDecode(rawFriends) as List)
            .map((e) => PsnFriend.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {}
    }

    final rawLocalProf = prefs.getString(_kLocalProfile);
    if (rawLocalProf != null && rawLocalProf.isNotEmpty) {
      try {
        final j = jsonDecode(rawLocalProf) as Map<String, dynamic>;
        localPsnId = j['psnId'] as String? ?? localPsnId;
        localConsole = j['console'] as String? ?? localConsole;
        localStoreRegion = j['storeRegion'] as String? ?? localStoreRegion;
        localCity = j['city'] as String? ?? localCity;
        localCurrentlyPlaying =
            j['currentlyPlaying'] as String? ?? localCurrentlyPlaying;
      } catch (_) {}
    }

    final rawLib = prefs.getString(_kLocalLibrary);
    if (rawLib != null && rawLib.isNotEmpty) {
      try {
        localLibrary = (jsonDecode(rawLib) as List)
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

    final rawParties = prefs.getString(_kParties);
    if (rawParties != null && rawParties.isNotEmpty) {
      try {
        parties = (jsonDecode(rawParties) as List)
            .map((e) => CiParty.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {}
    }
    if (parties.isEmpty) {
      parties = List<CiParty>.from(kStarterParties);
    }

    final rawChats = prefs.getString(_kPartyChats);
    if (rawChats != null && rawChats.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawChats) as Map<String, dynamic>;
        partyChats = decoded.map(
          (k, v) => MapEntry(
            k,
            (v as List)
                .map((m) => PartyChatMessage.fromJson(m as Map<String, dynamic>))
                .toList(),
          ),
        );
      } catch (_) {}
    }

    initialized = true;
    notifyListeners();
  }

  void setCurrency(String value) {
    currency = value;
    notifyListeners();
  }

  String formatStorePrice(StoreItem item) {
    if (item.priceXof <= 0) return 'Free';
    if (currency == 'EUR') return '€${item.finalEur.toStringAsFixed(2)}';
    if (currency == 'USD') return '\$${item.finalUsd.toStringAsFixed(2)}';
    return formatFcfa(item.finalXof);
  }

  /* ─────────────────── Real PSN NPSSO Linking & Sync ─────────────────── */

  Future<bool> linkPsnWithNpsso(String rawInput) async {
    syncingPsn = true;
    lastPsnError = null;
    notifyListeners();
    try {
      final bundle = await PsnService.syncWithNpsso(rawInput);
      psnAccount = bundle.account;
      psnTitles = bundle.titles;
      psnFriends = bundle.friends;
      localPsnId = bundle.account.onlineId;
      await _persistPsn();
      return true;
    } on PsnException catch (e) {
      lastPsnError = e.message;
      return false;
    } catch (e) {
      lastPsnError = 'Unexpected error while linking PSN: $e';
      return false;
    } finally {
      syncingPsn = false;
      notifyListeners();
    }
  }

  Future<bool> refreshPsnSync() async {
    if (psnAccount == null) return false;
    syncingPsn = true;
    lastPsnError = null;
    notifyListeners();
    try {
      final bundle = await PsnService.resyncExisting(psnAccount!);
      psnAccount = bundle.account;
      psnTitles = bundle.titles;
      psnFriends = bundle.friends;
      await _persistPsn();
      return true;
    } on PsnException catch (e) {
      lastPsnError = e.message;
      return false;
    } catch (e) {
      lastPsnError = 'Could not refresh PSN data: $e';
      return false;
    } finally {
      syncingPsn = false;
      notifyListeners();
    }
  }

  Future<void> unlinkPsn() async {
    psnAccount = null;
    psnTitles = [];
    psnFriends = [];
    lastPsnError = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kPsnAccount);
    await prefs.remove(_kPsnTitles);
    await prefs.remove(_kPsnFriends);
    notifyListeners();
  }

  Future<void> _persistPsn() async {
    final prefs = await SharedPreferences.getInstance();
    if (psnAccount != null) {
      await prefs.setString(_kPsnAccount, jsonEncode(psnAccount!.toJson()));
    }
    await prefs.setString(
      _kPsnTitles,
      jsonEncode(psnTitles.map((t) => t.toJson()).toList()),
    );
    await prefs.setString(
      _kPsnFriends,
      jsonEncode(psnFriends.map((f) => f.toJson()).toList()),
    );
  }

  /* ─────────────────── Real LAN PS4/PS5 Console Engine ─────────────────── */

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
        lastConsoleMessage =
            'Found ${found.length} PlayStation console${found.length > 1 ? 's' : ''} on your Wi-Fi!';
      } else {
        lastConsoleMessage = directIp != null && directIp.trim().isNotEmpty
            ? 'No PS4/PS5 replied at $directIp. Check that both devices share the same Wi-Fi and Rest Mode network access is on.'
            : 'No PS4/PS5 detected on this Wi-Fi yet. Ensure your console is powered on or in Rest Mode on the same Wi-Fi, or enter its IP manually.';
      }
      return found.length;
    } finally {
      scanningConsoles = false;
      notifyListeners();
    }
  }

  Future<String> wakeConsole(
    DiscoveredConsole console, {
    String userCredential = '',
  }) async {
    final msg = await ConsoleDiscoveryService.wakeConsole(
      console,
      userCredential: userCredential,
    );
    lastConsoleMessage = msg;
    notifyListeners();
    return msg;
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
      statusCode: 620,
      statusText: 'Saved manually (tap Wake or Scan)',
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

  /* ─────────────────── Local Profile, Library & CI Parties ─────────────────── */

  Future<void> updateLocalProfile({
    required String psnId,
    required String console,
    required String storeRegion,
    required String city,
    required String currentlyPlaying,
  }) async {
    localPsnId = psnId.trim().isNotEmpty ? psnId.trim() : localPsnId;
    localConsole = console;
    localStoreRegion = storeRegion;
    localCity = city;
    localCurrentlyPlaying = currentlyPlaying.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kLocalProfile,
      jsonEncode({
        'psnId': localPsnId,
        'console': localConsole,
        'storeRegion': localStoreRegion,
        'city': localCity,
        'currentlyPlaying': localCurrentlyPlaying,
      }),
    );
    notifyListeners();
  }

  Future<void> upsertLibraryFromStore(StoreItem item, String status) async {
    final idx = localLibrary.indexWhere((g) => g.id == item.id);
    final existing = idx >= 0 ? localLibrary[idx] : null;
    final updated = LocalLibraryGame(
      id: item.id,
      title: item.title,
      platform: item.platforms.contains('PS5') ? 'PS5' : 'PS4',
      status: status,
      hoursPlayed: existing?.hoursPlayed ?? (status == 'playing' ? 4 : 0),
      trophiesEarned: existing?.trophiesEarned ?? 0,
      trophiesTotal: existing?.trophiesTotal ?? item.trophyCount,
      platinum: existing?.platinum ?? false,
      rating: existing?.rating ?? 5,
      accentFrom: item.accentFrom,
      accentTo: item.accentTo,
      updatedAt: DateTime.now().toIso8601String(),
    );
    if (idx >= 0) {
      localLibrary[idx] = updated;
    } else {
      localLibrary.insert(0, updated);
    }
    if (status == 'playing') {
      localCurrentlyPlaying = item.title;
    }
    await _persistLibrary();
    notifyListeners();
  }

  Future<void> saveLibraryEntry(LocalLibraryGame updated) async {
    final idx = localLibrary.indexWhere((g) => g.id == updated.id);
    if (idx >= 0) {
      localLibrary[idx] = updated;
    } else {
      localLibrary.insert(0, updated);
    }
    await _persistLibrary();
    notifyListeners();
  }

  Future<void> deleteLibraryEntry(String id) async {
    localLibrary.removeWhere((g) => g.id == id);
    await _persistLibrary();
    notifyListeners();
  }

  Future<void> _persistLibrary() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kLocalLibrary,
      jsonEncode(localLibrary.map((g) => g.toJson()).toList()),
    );
  }

  Future<void> createParty({
    required String title,
    required String gameTitle,
    required String platform,
    required String city,
    required int maxPlayers,
    required bool micRequired,
  }) async {
    final party = CiParty(
      id: 'party-${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      gameTitle: gameTitle.trim(),
      hostPsnId: activeOnlineId,
      platform: platform,
      city: city,
      maxPlayers: maxPlayers,
      micRequired: micRequired,
      members: [activeOnlineId],
      createdAt: DateTime.now().toIso8601String(),
    );
    parties.insert(0, party);
    await _persistParties();
    notifyListeners();
  }

  Future<void> toggleJoinParty(String partyId) async {
    final idx = parties.indexWhere((p) => p.id == partyId);
    if (idx < 0) return;
    final p = parties[idx];
    final members = List<String>.from(p.members);
    if (members.contains(activeOnlineId)) {
      members.remove(activeOnlineId);
    } else if (members.length < p.maxPlayers) {
      members.add(activeOnlineId);
    }
    parties[idx] = p.copyWith(members: members);
    await _persistParties();
    notifyListeners();
  }

  Future<void> sendPartyMessage(String partyId, String text) async {
    final clean = text.trim();
    if (clean.isEmpty) return;
    final now = DateTime.now();
    final timeLabel =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final msg = PartyChatMessage(
      id: 'msg-${now.millisecondsSinceEpoch}',
      sender: activeOnlineId,
      text: clean,
      timeLabel: timeLabel,
      isMine: true,
    );
    final list = List<PartyChatMessage>.from(partyChats[partyId] ?? const []);
    list.add(msg);
    partyChats[partyId] = list;
    await _persistPartyChats();
    notifyListeners();
  }

  Future<void> _persistParties() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kParties,
      jsonEncode(parties.map((p) => p.toJson()).toList()),
    );
  }

  Future<void> _persistPartyChats() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = partyChats.map(
      (k, v) => MapEntry(k, v.map((m) => m.toJson()).toList()),
    );
    await prefs.setString(_kPartyChats, jsonEncode(encoded));
  }
}
