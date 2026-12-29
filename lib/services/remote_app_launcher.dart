import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/services.dart';

class RemotePlayAppInfo {
  final String name;
  final String subtitle;
  final List<String> packageCandidates;
  final String downloadUrl;
  final String badge;

  const RemotePlayAppInfo({
    required this.name,
    required this.subtitle,
    required this.packageCandidates,
    required this.downloadUrl,
    required this.badge,
  });
}

class RemoteAppLauncher {
  static const MethodChannel _channel = MethodChannel('ci.psapp/launcher');

  static const List<RemotePlayAppInfo> ps5RemoteApps = [
    RemotePlayAppInfo(
      name: 'Chiaki-ng',
      subtitle: 'Free & open-source PS5/PS4 full controller + 1080p stream (works in CI)',
      packageCandidates: [
        'io.github.streetpea.chiaking',
        'com.metallic.chiaki',
        'com.metallic.chiaki.debug',
      ],
      downloadUrl: 'https://github.com/streetpea/chiaki-ng/releases/latest',
      badge: 'Recommended · Free',
    ),
    RemotePlayAppInfo(
      name: 'PXPlay (PSPlay)',
      subtitle: 'Pro third-party PS5 DualSense & touchscreen remote controller',
      packageCandidates: ['psplay.grill.com'],
      downloadUrl: 'https://streamingdv.com/shop-list-ns.php',
      badge: 'Pro Remote',
    ),
    RemotePlayAppInfo(
      name: 'PS Remote Play',
      subtitle: 'Official Sony Remote Play client (if installed on your device)',
      packageCandidates: ['com.playstation.remoteplay'],
      downloadUrl: 'https://www.playstation.com/remote-play/',
      badge: 'Official Sony',
    ),
  ];

  static Future<String?> findInstalledPackage(List<String> candidates) async {
    for (final pkg in candidates) {
      try {
        final installed = await _channel.invokeMethod<bool>(
          'isAppInstalled',
          {'packageName': pkg},
        );
        if (installed == true) return pkg;
      } catch (_) {
        // Ignore on non-Android platforms or tests
      }
    }
    return null;
  }

  static Future<bool> launchPackage(String packageName) async {
    try {
      final launched = await _channel.invokeMethod<bool>(
        'launchApp',
        {'packageName': packageName},
      );
      return launched == true;
    } catch (_) {
      return false;
    }
  }

  /// Converts a numeric PSN Account ID (uint64 string) into the exact
  /// Base64 little-endian 8-byte Account ID required by Chiaki / Chiaki-ng
  /// when registering a PS5 or PS4.
  static String? computeChiakiAccountId(String numericAccountId) {
    final cleaned = numericAccountId.trim();
    if (cleaned.isEmpty) return null;
    final big = BigInt.tryParse(cleaned);
    if (big == null || big < BigInt.zero) return null;

    final bytes = Uint8List(8);
    var value = big;
    final mask = BigInt.from(0xFF);
    for (var i = 0; i < 8; i++) {
      bytes[i] = (value & mask).toInt();
      value = value >> 8;
    }
    return base64Encode(bytes);
  }
}
