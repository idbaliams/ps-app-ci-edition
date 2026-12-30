import 'dart:async';
import 'dart:convert';
import 'dart:io';
import '../models/ps_models.dart';

enum WakeResultStatus {
  sent,
  invalidOrMissingKey,
  networkError,
}

class WakeResult {
  final WakeResultStatus status;
  final String? errorDetail;

  const WakeResult(this.status, {this.errorDetail});
}

/// Native PlayStation LAN Device Discovery Protocol (DDP) & Wake-Up engine.
/// Uses real UDP sockets on port 9302 (PS5) and port 987 (PS4) over the user's
/// local Wi-Fi network.
class ConsoleDiscoveryService {
  static const int ps5Port = 9302;
  static const int ps4Port = 987;

  static const String _ps5SearchPacket =
      'SRCH * HTTP/1.1\ndevice-discovery-protocol-version:00030010\n';
  static const String _ps4SearchPacket =
      'SRCH * HTTP/1.1\ndevice-discovery-protocol-version:00020020\n';

  /// Discover PS5 and PS4 consoles on the local Wi-Fi network via UDP broadcast.
  static Future<List<DiscoveredConsole>> discoverConsoles({
    Duration timeout = const Duration(seconds: 3),
    String? directIp,
  }) async {
    final discovered = <String, DiscoveredConsole>{};
    RawDatagramSocket? socket;

    try {
      socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
      socket.broadcastEnabled = true;

      final completer = Completer<void>();

      socket.listen((event) {
        if (event != RawSocketEvent.read) return;
        final datagram = socket?.receive();
        if (datagram == null) return;
        final raw = utf8.decode(datagram.data, allowMalformed: true);
        final parsed = _parseDdpResponse(
          raw,
          datagram.address.address,
          datagram.port,
        );
        if (parsed != null) {
          discovered['${parsed.ip}:${parsed.port}'] = parsed;
        }
      });

      final targets = await _collectTargets(directIp);
      final ps5Bytes = utf8.encode(_ps5SearchPacket);
      final ps4Bytes = utf8.encode(_ps4SearchPacket);

      for (var burst = 0; burst < 2; burst++) {
        for (final target in targets) {
          try {
            socket.send(ps5Bytes, target, ps5Port);
            socket.send(ps4Bytes, target, ps4Port);
          } catch (_) {
            // Ignore unreachable interfaces
          }
        }
        if (burst == 0) {
          await Future<void>.delayed(const Duration(milliseconds: 350));
        }
      }

      Timer(timeout, () {
        if (!completer.isCompleted) completer.complete();
      });

      await completer.future;
    } catch (_) {
      // Return whatever was discovered
    } finally {
      socket?.close();
    }

    final list = discovered.values.toList();
    list.sort((a, b) => a.hostName.compareTo(b.hostName));
    return list;
  }

  /// Parses an up to 8-character hexadecimal registration key (`regist_key`)
  /// into the decimal integer required by Sony's DDP WAKEUP packet.
  static int? parseWakeCredential(String hexInput) {
    final key = hexInput.trim();
    if (key.isEmpty || key.length > 8) return null;
    if (!RegExp(r'^[0-9a-fA-F]{1,8}$').hasMatch(key)) return null;
    return int.tryParse(key, radix: 16);
  }

  /// Send a PlayStation DDP WAKEUP packet to turn on a PS5 or PS4 from Rest Mode.
  /// Matches Chiaki-ng's DDP format: `client-type:vr` and decimal `user-credential`.
  static Future<WakeResult> wakeConsole(
    DiscoveredConsole console, {
    required String userCredentialHex,
  }) async {
    final cred = parseWakeCredential(userCredentialHex);
    if (cred == null) {
      return const WakeResult(WakeResultStatus.invalidOrMissingKey);
    }

    RawDatagramSocket? socket;
    try {
      final addr = InternetAddress(console.ip);
      socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
      socket.broadcastEnabled = true;

      final isPs5 = console.isPs5;
      final protocolVersion = isPs5 ? '00030010' : '00020020';

      final packet = StringBuffer()
        ..write('WAKEUP * HTTP/1.1\n')
        ..write('client-type:vr\n')
        ..write('auth-type:R\n')
        ..write('model:w\n')
        ..write('app-type:r\n')
        ..write('user-credential:$cred\n')
        ..write('device-discovery-protocol-version:$protocolVersion\n');

      final bytes = utf8.encode(packet.toString());
      final port = isPs5 ? ps5Port : ps4Port;

      for (var i = 0; i < 3; i++) {
        socket.send(bytes, addr, port);
        await Future<void>.delayed(const Duration(milliseconds: 120));
      }

      return const WakeResult(WakeResultStatus.sent);
    } catch (e) {
      return WakeResult(
        WakeResultStatus.networkError,
        errorDetail: e.toString(),
      );
    } finally {
      socket?.close();
    }
  }

  static Future<List<InternetAddress>> _collectTargets(String? directIp) async {
    final targets = <InternetAddress>[];
    if (directIp != null && directIp.trim().isNotEmpty) {
      final parsed = InternetAddress.tryParse(directIp.trim());
      if (parsed != null) {
        targets.add(parsed);
        return targets;
      }
    }

    targets.add(InternetAddress('255.255.255.255'));

    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLoopback: false,
      );
      for (final iface in interfaces) {
        for (final addr in iface.addresses) {
          final parts = addr.address.split('.');
          if (parts.length == 4) {
            final subnetBroadcast =
                InternetAddress('${parts[0]}.${parts[1]}.${parts[2]}.255');
            if (!targets.any((t) => t.address == subnetBroadcast.address)) {
              targets.add(subnetBroadcast);
            }
          }
        }
      }
    } catch (_) {
      // Fallback to 255.255.255.255
    }
    return targets;
  }

  static DiscoveredConsole? _parseDdpResponse(
    String raw,
    String ip,
    int remotePort,
  ) {
    final lines = raw
        .split(RegExp(r'\r?\n'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    if (lines.isEmpty || !lines.first.startsWith('HTTP/1.1')) {
      return null;
    }

    final statusParts = lines.first.split(' ');
    final statusCode =
        statusParts.length >= 2 ? int.tryParse(statusParts[1]) ?? 620 : 620;

    final headers = <String, String>{};
    for (var i = 1; i < lines.length; i++) {
      final idx = lines[i].indexOf(':');
      if (idx > 0) {
        final key = lines[i].substring(0, idx).trim().toLowerCase();
        final value = lines[i].substring(idx + 1).trim();
        headers[key] = value;
      }
    }

    final hostType =
        headers['host-type'] ?? (remotePort == ps5Port ? 'PS5' : 'PS4');
    final hostName = headers['host-name'] ?? '$hostType ($ip)';
    final hostId = headers['host-id'] ?? ip;
    final runningAppName = headers['running-app-name'] ?? '';
    final runningAppTitleId = headers['running-app-titleid'] ?? '';
    final systemVersion = headers['system-version'] ?? '';

    return DiscoveredConsole(
      ip: ip,
      hostId: hostId,
      hostName: hostName,
      hostType: hostType,
      statusCode: statusCode,
      runningAppName: runningAppName,
      runningAppTitleId: runningAppTitleId,
      systemVersion: systemVersion,
      port: remotePort == ps4Port ? ps4Port : ps5Port,
      lastSeenIso: DateTime.now().toIso8601String(),
    );
  }
}
