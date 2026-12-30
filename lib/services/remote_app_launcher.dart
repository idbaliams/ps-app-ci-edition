import 'dart:convert';
import 'package:flutter/services.dart';

enum RemoteAppId { chiaki, pxplay, remoteplay }

class RemotePlayAppInfo {
  final RemoteAppId id;
  final String name;
  final List<String> packageCandidates;
  final String downloadUrl;

  const RemotePlayAppInfo({
    required this.id,
    required this.name,
    required this.packageCandidates,
    required this.downloadUrl,
  });
}

class RemoteAppLauncher {
  static const MethodChannel _channel = MethodChannel('ci.psapp/launcher');

  static const List<RemotePlayAppInfo> ps5RemoteApps = [
    RemotePlayAppInfo(
      id: RemoteAppId.chiaki,
      name: 'Chiaki-ng',
      packageCandidates: [
        'io.github.streetpea.chiaking',
        'com.metallic.chiaki',
        'com.metallic.chiaki.debug',
      ],
      downloadUrl: 'https://github.com/streetpea/chiaki-ng/releases/latest',
    ),
    RemotePlayAppInfo(
      id: RemoteAppId.pxplay,
      name: 'PXPlay (PSPlay)',
      packageCandidates: ['psplay.grill.com'],
      downloadUrl: 'https://streamingdv.com/shop-list-ns.php',
    ),
    RemotePlayAppInfo(
      id: RemoteAppId.remoteplay,
      name: 'PS Remote Play',
      packageCandidates: ['com.playstation.remoteplay'],
      downloadUrl: 'https://www.playstation.com/remote-play/',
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
  /// Base64 little-endian 8-byte Account ID required by Chiaki / Chiaki-ng.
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
