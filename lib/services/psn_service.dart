import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/ps_models.dart';

class PsnException implements Exception {
  final String message;
  const PsnException(this.message);

  @override
  String toString() => message;
}

class PsnSyncBundle {
  final PsnAccountData account;
  final List<PsnTrophyTitle> titles;
  final List<PsnFriend> friends;

  const PsnSyncBundle({
    required this.account,
    required this.titles,
    required this.friends,
  });
}

/// Real PlayStation Network NPSSO -> OAuth Token -> Live PSN API client.
/// Never asks for or stores the user's PSN password; users sign in directly
/// on Sony's official playstation.com domain and paste their NPSSO cookie code.
class PsnService {
  static const String _clientId = '09515159-7237-4370-9b40-3806e67c0891';
  static const String _redirectUri = 'com.scee.psxandroid.scecompcall://redirect';
  static const String _basicAuth =
      'Basic MDk1MTUxNTktNzIzNy00MzcwLTliNDAtMzgwNmU2N2MwODkxOnVjUGprYTV0bnRCMktxc1A=';

  /// Accepts either a raw 64-char NPSSO code or Sony's JSON `{"npsso":"..."}`.
  static String extractNpsso(String rawInput) {
    final trimmed = rawInput.trim();
    if (trimmed.isEmpty) {
      throw const PsnException('Please paste your NPSSO code first.');
    }
    if (trimmed.startsWith('{')) {
      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is Map && decoded['npsso'] is String) {
          final code = (decoded['npsso'] as String).trim();
          if (code.length >= 20) return code;
        }
      } catch (_) {
        // Fall through to regex extraction
      }
    }
    final match = RegExp(r'"npsso"\s*:\s*"([^"]+)"').firstMatch(trimmed);
    if (match != null && match.group(1) != null) {
      return match.group(1)!.trim();
    }
    final cleaned = trimmed.replaceAll(RegExp(r'\s+'), '');
    if (cleaned.length < 32) {
      throw const PsnException(
        'Invalid NPSSO format. Copy the full 64-character value from Sony’s ssocookie page.',
      );
    }
    return cleaned;
  }

  /// Step 1: Exchange NPSSO cookie for Sony OAuth access code.
  static Future<String> _exchangeNpssoForAccessCode(String npsso) async {
    final uri = Uri.https(
      'ca.account.sony.com',
      '/api/authz/v3/oauth/authorize',
      {
        'access_type': 'offline',
        'client_id': _clientId,
        'redirect_uri': _redirectUri,
        'response_type': 'code',
        'scope': 'psn:mobile.v2.core psn:clientapp',
      },
    );

    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 15);

    try {
      final request = await client.getUrl(uri);
      request.followRedirects = false;
      request.headers.set('Cookie', 'npsso=$npsso');
      request.headers.set(
        'User-Agent',
        'PlayStationApp/24.10.0 (Android 14; Mobile)',
      );

      final response = await request.close();
      final location = response.headers.value(HttpHeaders.locationHeader);
      await response.drain<void>();

      if (location == null || !location.contains('code=')) {
        throw const PsnException(
          'Sony rejected this NPSSO token (it may be expired or you are not signed in on playstation.com). Get a fresh NPSSO code and try again.',
        );
      }

      final redirectUri = Uri.parse(location);
      final code = redirectUri.queryParameters['code'];
      if (code == null || code.isEmpty) {
        throw const PsnException(
          'Could not extract PSN authorization code from Sony response.',
        );
      }
      return code;
    } on SocketException {
      throw const PsnException(
        'No internet connection or unable to reach Sony PSN servers.',
      );
    } finally {
      client.close(force: true);
    }
  }

  /// Step 2: Exchange OAuth code for Bearer access_token & refresh_token.
  static Future<Map<String, String>> _exchangeCodeForTokens(String code) async {
    final uri = Uri.https('ca.account.sony.com', '/api/authz/v3/oauth/token');
    final resp = await http
        .post(
          uri,
          headers: {
            'Authorization': _basicAuth,
            'Content-Type': 'application/x-www-form-urlencoded',
          },
          body: {
            'code': code,
            'redirect_uri': _redirectUri,
            'grant_type': 'authorization_code',
            'token_format': 'jwt',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (resp.statusCode != 200) {
      throw PsnException(
        'Sony OAuth token exchange failed (HTTP ${resp.statusCode}). Please get a fresh NPSSO code.',
      );
    }

    final json = jsonDecode(resp.body) as Map<String, dynamic>;
    final accessToken = json['access_token'] as String? ?? '';
    final refreshToken = json['refresh_token'] as String? ?? '';
    if (accessToken.isEmpty) {
      throw const PsnException('Sony did not return a valid access token.');
    }
    return {
      'accessToken': accessToken,
      'refreshToken': refreshToken,
    };
  }

  /// Refresh an expired access token using saved refresh_token.
  static Future<Map<String, String>> refreshTokens(String refreshToken) async {
    final uri = Uri.https('ca.account.sony.com', '/api/authz/v3/oauth/token');
    final resp = await http
        .post(
          uri,
          headers: {
            'Authorization': _basicAuth,
            'Content-Type': 'application/x-www-form-urlencoded',
          },
          body: {
            'refresh_token': refreshToken,
            'grant_type': 'refresh_token',
            'scope': 'psn:mobile.v2.core psn:clientapp',
            'token_format': 'jwt',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (resp.statusCode != 200) {
      throw const PsnException(
        'Session refresh failed. Please paste a new NPSSO code from Sony.',
      );
    }
    final json = jsonDecode(resp.body) as Map<String, dynamic>;
    return {
      'accessToken': json['access_token'] as String? ?? '',
      'refreshToken': (json['refresh_token'] as String?) ?? refreshToken,
    };
  }

  /// Full sync using an NPSSO code (or existing access/refresh tokens).
  static Future<PsnSyncBundle> syncWithNpsso(String rawInput) async {
    final npsso = extractNpsso(rawInput);
    final code = await _exchangeNpssoForAccessCode(npsso);
    final tokens = await _exchangeCodeForTokens(code);
    return _fetchAllPsnData(
      npsso: npsso,
      accessToken: tokens['accessToken']!,
      refreshToken: tokens['refreshToken']!,
    );
  }

  /// Re-sync using existing saved PSN account tokens (auto-refreshing if needed).
  static Future<PsnSyncBundle> resyncExisting(PsnAccountData existing) async {
    try {
      return await _fetchAllPsnData(
        npsso: existing.npsso,
        accessToken: existing.accessToken,
        refreshToken: existing.refreshToken,
      );
    } on PsnException {
      if (existing.refreshToken.isNotEmpty) {
        final refreshed = await refreshTokens(existing.refreshToken);
        return _fetchAllPsnData(
          npsso: existing.npsso,
          accessToken: refreshed['accessToken']!,
          refreshToken: refreshed['refreshToken']!,
        );
      }
      if (existing.npsso.isNotEmpty) {
        return syncWithNpsso(existing.npsso);
      }
      rethrow;
    }
  }

  static Map<String, String> _authHeaders(String accessToken) => {
        'Authorization': 'Bearer $accessToken',
        'Accept': 'application/json',
        'Accept-Language': 'en-US',
      };

  static Future<PsnSyncBundle> _fetchAllPsnData({
    required String npsso,
    required String accessToken,
    required String refreshToken,
  }) async {
    final headers = _authHeaders(accessToken);

    // 1. Account ID & Profile
    String accountId = '';
    String onlineId = 'PSN_Player';
    String avatarUrl = '';
    String aboutMe = '';
    bool isPlus = false;

    final devicesOrAccountResp = await http
        .get(
          Uri.https(
            'm.np.playstation.com',
            '/api/userProfile/v1/internal/users/me/profiles',
          ),
          headers: headers,
        )
        .timeout(const Duration(seconds: 15));

    if (devicesOrAccountResp.statusCode == 401) {
      throw const PsnException('PSN token expired (401).');
    }

    if (devicesOrAccountResp.statusCode == 200) {
      final p = jsonDecode(devicesOrAccountResp.body) as Map<String, dynamic>;
      onlineId = (p['onlineId'] as String?) ?? onlineId;
      aboutMe = (p['aboutMe'] as String?) ?? '';
      isPlus = p['isPlus'] == true;
      final avatars = p['avatars'];
      if (avatars is List && avatars.isNotEmpty) {
        final last = avatars.last;
        if (last is Map && last['url'] is String) {
          avatarUrl = last['url'] as String;
        }
      }
    }

    // Fallback/supplemental profile endpoint to also get accountId reliably
    final accountResp = await http
        .get(
          Uri.https(
            'dms.api.playstation.com',
            '/api/v1/devices/accounts/me',
            {'includeFields': 'device,systemData'},
          ),
          headers: headers,
        )
        .timeout(const Duration(seconds: 12));

    if (accountResp.statusCode == 200) {
      try {
        final j = jsonDecode(accountResp.body) as Map<String, dynamic>;
        accountId = (j['accountId'] as String?) ?? accountId;
      } catch (_) {}
    }

    // 2. Trophy Summary
    int trophyLevel = 1;
    int progress = 0;
    int platinum = 0;
    int gold = 0;
    int silver = 0;
    int bronze = 0;

    final summaryResp = await http
        .get(
          Uri.https(
            'm.np.playstation.com',
            '/api/trophy/v1/users/me/trophySummary',
          ),
          headers: headers,
        )
        .timeout(const Duration(seconds: 15));

    if (summaryResp.statusCode == 200) {
      final s = jsonDecode(summaryResp.body) as Map<String, dynamic>;
      accountId = (s['accountId'] as String?) ?? accountId;
      trophyLevel = (s['trophyLevel'] as num?)?.toInt() ?? 1;
      progress = (s['progress'] as num?)?.toInt() ?? 0;
      final earned = s['earnedTrophies'];
      if (earned is Map) {
        platinum = (earned['platinum'] as num?)?.toInt() ?? 0;
        gold = (earned['gold'] as num?)?.toInt() ?? 0;
        silver = (earned['silver'] as num?)?.toInt() ?? 0;
        bronze = (earned['bronze'] as num?)?.toInt() ?? 0;
      }
    }

    // If onlineId wasn't returned above and we now have accountId, fetch profile by accountId
    if (onlineId == 'PSN_Player' && accountId.isNotEmpty) {
      final byIdResp = await http
          .get(
            Uri.https(
              'm.np.playstation.com',
              '/api/userProfile/v1/internal/users/profiles',
              {'accountIds': accountId},
            ),
            headers: headers,
          )
          .timeout(const Duration(seconds: 12));
      if (byIdResp.statusCode == 200) {
        final j = jsonDecode(byIdResp.body) as Map<String, dynamic>;
        final list = j['profiles'];
        if (list is List && list.isNotEmpty && list.first is Map) {
          final prof = list.first as Map<String, dynamic>;
          onlineId = (prof['onlineId'] as String?) ?? onlineId;
          aboutMe = (prof['aboutMe'] as String?) ?? aboutMe;
          isPlus = prof['isPlus'] == true;
          final avatars = prof['avatars'];
          if (avatars is List && avatars.isNotEmpty && avatars.last is Map) {
            avatarUrl = (avatars.last['url'] as String?) ?? avatarUrl;
          }
        }
      }
    }

    // 3. Real Played Games / Trophy Titles
    final titles = <PsnTrophyTitle>[];
    final titlesResp = await http
        .get(
          Uri.https(
            'm.np.playstation.com',
            '/api/trophy/v1/users/me/trophyTitles',
            {'limit': '40'},
          ),
          headers: headers,
        )
        .timeout(const Duration(seconds: 15));

    if (titlesResp.statusCode == 200) {
      final tJson = jsonDecode(titlesResp.body) as Map<String, dynamic>;
      final rawTitles = tJson['trophyTitles'];
      if (rawTitles is List) {
        for (final item in rawTitles) {
          if (item is! Map<String, dynamic>) continue;
          final earned = item['earnedTrophies'] as Map<String, dynamic>? ?? {};
          final defined =
              item['definedTrophies'] as Map<String, dynamic>? ?? {};
          final defTotal = ((defined['platinum'] as num?)?.toInt() ?? 0) +
              ((defined['gold'] as num?)?.toInt() ?? 0) +
              ((defined['silver'] as num?)?.toInt() ?? 0) +
              ((defined['bronze'] as num?)?.toInt() ?? 0);

          titles.add(
            PsnTrophyTitle(
              npCommunicationId: item['npCommunicationId'] as String? ?? '',
              titleName: item['trophyTitleName'] as String? ?? 'Unknown Game',
              platform: item['trophyTitlePlatform'] as String? ?? 'PS5',
              iconUrl: item['trophyTitleIconUrl'] as String? ?? '',
              progress: (item['progress'] as num?)?.toInt() ?? 0,
              earnedPlatinum: (earned['platinum'] as num?)?.toInt() ?? 0,
              earnedGold: (earned['gold'] as num?)?.toInt() ?? 0,
              earnedSilver: (earned['silver'] as num?)?.toInt() ?? 0,
              earnedBronze: (earned['bronze'] as num?)?.toInt() ?? 0,
              definedTotal: defTotal,
              lastUpdated: item['lastUpdatedDateTime'] as String? ?? '',
            ),
          );
        }
      }
    }

    // 4. Real PSN Friends List + Profiles + Presence
    final friends = <PsnFriend>[];
    final friendsResp = await http
        .get(
          Uri.https(
            'm.np.playstation.com',
            '/api/userProfile/v1/internal/users/me/friends',
            {'limit': '40'},
          ),
          headers: headers,
        )
        .timeout(const Duration(seconds: 15));

    if (friendsResp.statusCode == 200) {
      final fJson = jsonDecode(friendsResp.body) as Map<String, dynamic>;
      final friendIds =
          List<String>.from(fJson['friends'] as List? ?? const []).take(30).toList();

      if (friendIds.isNotEmpty) {
        final joinedIds = friendIds.join(',');
        final profilesFuture = http
            .get(
              Uri.https(
                'm.np.playstation.com',
                '/api/userProfile/v1/internal/users/profiles',
                {'accountIds': joinedIds},
              ),
              headers: headers,
            )
            .timeout(const Duration(seconds: 15));

        final presenceFuture = http
            .get(
              Uri.https(
                'm.np.playstation.com',
                '/api/userProfile/v1/internal/users/basicPresences',
                {'accountIds': joinedIds, 'type': 'primary'},
              ),
              headers: headers,
            )
            .timeout(const Duration(seconds: 15));

        final results = await Future.wait([profilesFuture, presenceFuture]);
        final profResp = results[0];
        final presResp = results[1];

        final presenceById = <String, Map<String, dynamic>>{};
        if (presResp.statusCode == 200) {
          final pj = jsonDecode(presResp.body) as Map<String, dynamic>;
          final list = pj['basicPresences'];
          if (list is List) {
            for (final entry in list) {
              if (entry is Map<String, dynamic> &&
                  entry['accountId'] is String) {
                presenceById[entry['accountId'] as String] = entry;
              }
            }
          }
        }

        if (profResp.statusCode == 200) {
          final pj = jsonDecode(profResp.body) as Map<String, dynamic>;
          final list = pj['profiles'];
          if (list is List) {
            for (var i = 0; i < list.length && i < friendIds.length; i++) {
              final prof = list[i];
              if (prof is! Map<String, dynamic>) continue;
              final fId = friendIds[i];
              final pres = presenceById[fId] ?? const <String, dynamic>{};
              final onlineStatus =
                  (pres['availability'] as String?) == 'availableToPlay'
                      ? 'online'
                      : 'offline';
              String currentGame = '';
              String platform = (pres['primaryPlatformInfo'] is Map)
                  ? ((pres['primaryPlatformInfo'] as Map)['platform']
                          as String? ??
                      '')
                  : '';
              final gameList = pres['gameTitleInfoList'];
              if (gameList is List &&
                  gameList.isNotEmpty &&
                  gameList.first is Map) {
                currentGame =
                    (gameList.first['titleName'] as String?) ?? '';
                if (platform.isEmpty) {
                  platform =
                      (gameList.first['format'] as String?) ?? '';
                }
              }

              String fAvatar = '';
              final avatars = prof['avatars'];
              if (avatars is List &&
                  avatars.isNotEmpty &&
                  avatars.last is Map) {
                fAvatar = (avatars.last['url'] as String?) ?? '';
              }

              friends.add(
                PsnFriend(
                  accountId: fId,
                  onlineId: (prof['onlineId'] as String?) ?? 'PSN_Friend',
                  avatarUrl: fAvatar,
                  isPlus: prof['isPlus'] == true,
                  onlineStatus: onlineStatus,
                  currentGame: currentGame,
                  platform: platform,
                ),
              );
            }
          }
        }
      }
    }

    friends.sort((a, b) => (b.isOnline ? 1 : 0) - (a.isOnline ? 1 : 0));

    final account = PsnAccountData(
      accountId: accountId,
      onlineId: onlineId,
      avatarUrl: avatarUrl,
      aboutMe: aboutMe,
      isPlus: isPlus,
      trophyLevel: trophyLevel,
      progress: progress,
      platinum: platinum,
      gold: gold,
      silver: silver,
      bronze: bronze,
      lastSyncedIso: DateTime.now().toIso8601String(),
      npsso: npsso,
      accessToken: accessToken,
      refreshToken: refreshToken,
    );

    return PsnSyncBundle(account: account, titles: titles, friends: friends);
  }
}
