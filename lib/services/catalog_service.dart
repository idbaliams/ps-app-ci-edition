import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../data/ci_seed_data.dart';
import '../models/ps_models.dart';

class CatalogBundle {
  final List<StoreItem> items;
  final List<GuideArticle> guides;
  final String lastUpdated;
  final bool loadedFromNetwork;

  const CatalogBundle({
    required this.items,
    required this.guides,
    required this.lastUpdated,
    required this.loadedFromNetwork,
  });
}

/// Fetches live FCFA/EUR/USD store pricing & bilingual guides from remote JSON
/// with local cache fallback so prices stay fresh without rebuilding the APK.
class CatalogService {
  static const String remoteCatalogUrl =
      'https://raw.githubusercontent.com/idbaliams/ps-app-ci-edition/main/data/catalog.json';
  static const String _cacheKey = 'ivoryplay_remote_catalog_cache_v2';

  static Future<CatalogBundle> loadCachedOrFallback() async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString(_cacheKey);
    if (cached != null && cached.isNotEmpty) {
      final parsed = _parseRaw(cached, fromNetwork: false);
      if (parsed != null) return parsed;
    }
    return const CatalogBundle(
      items: kFallbackCatalog,
      guides: kFallbackGuides,
      lastUpdated: kFallbackLastUpdated,
      loadedFromNetwork: false,
    );
  }

  static Future<CatalogBundle?> fetchLive() async {
    try {
      final resp = await http
          .get(Uri.parse(remoteCatalogUrl))
          .timeout(const Duration(seconds: 10));
      if (resp.statusCode != 200) return null;
      final parsed = _parseRaw(resp.body, fromNetwork: true);
      if (parsed == null) return null;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_cacheKey, resp.body);
      return parsed;
    } catch (_) {
      return null;
    }
  }

  static CatalogBundle? _parseRaw(String raw, {required bool fromNetwork}) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      final lastUpdated =
          decoded['lastUpdated'] as String? ?? kFallbackLastUpdated;
      final rawItems = decoded['items'];
      final rawGuides = decoded['guides'];

      final items = rawItems is List
          ? rawItems
              .whereType<Map<String, dynamic>>()
              .map(StoreItem.fromJson)
              .toList()
          : kFallbackCatalog;

      final guides = rawGuides is List
          ? rawGuides
              .whereType<Map<String, dynamic>>()
              .map(GuideArticle.fromJson)
              .toList()
          : kFallbackGuides;

      if (items.isEmpty) return null;

      return CatalogBundle(
        items: items,
        guides: guides.isNotEmpty ? guides : kFallbackGuides,
        lastUpdated: lastUpdated,
        loadedFromNetwork: fromNetwork,
      );
    } catch (_) {
      return null;
    }
  }
}
