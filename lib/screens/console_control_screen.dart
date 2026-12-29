import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/ps_models.dart';
import '../services/app_state.dart';
import '../services/remote_app_launcher.dart';
import '../theme/ps_theme.dart';
import '../widgets/ps_widgets.dart';
import 'psn_link_screen.dart';

class ConsoleControlScreen extends StatefulWidget {
  final AppState state;
  const ConsoleControlScreen({super.key, required this.state});

  @override
  State<ConsoleControlScreen> createState() => _ConsoleControlScreenState();
}

class _ConsoleControlScreenState extends State<ConsoleControlScreen> {
  final Map<String, String?> _installedPackages = {};
  final _manualAccountIdCtrl = TextEditingController();
  bool _checkingApps = true;
  bool _waking = false;

  @override
  void initState() {
    super.initState();
    if (widget.state.psnAccount?.accountId.isNotEmpty ?? false) {
      _manualAccountIdCtrl.text = widget.state.psnAccount!.accountId;
    }
    _detectInstalledRemoteApps();
  }

  @override
  void dispose() {
    _manualAccountIdCtrl.dispose();
    super.dispose();
  }

  Future<void> _detectInstalledRemoteApps() async {
    final map = <String, String?>{};
    for (final app in RemoteAppLauncher.ps5RemoteApps) {
      map[app.name] =
          await RemoteAppLauncher.findInstalledPackage(app.packageCandidates);
    }
    if (!mounted) return;
    setState(() {
      _installedPackages
        ..clear()
        ..addAll(map);
      _checkingApps = false;
    });
  }

  Future<void> _openUrl(String url) async {
    final ok = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Open in browser: $url')),
      );
    }
  }

  Future<void> _wakeAndRefresh(DiscoveredConsole console) async {
    setState(() => _waking = true);
    final msg = await widget.state.wakeConsole(console);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
    await Future<void>.delayed(const Duration(seconds: 3));
    await widget.state.scanForConsoles(directIp: console.ip);
    if (mounted) {
      setState(() => _waking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final s = widget.state;
        final ps5 = s.consoles.isNotEmpty ? s.consoles.first : null;
        final activeNumericId = _manualAccountIdCtrl.text.trim().isNotEmpty
            ? _manualAccountIdCtrl.text.trim()
            : (s.psnAccount?.accountId ?? '');
        final chiakiBase64 =
            RemoteAppLauncher.computeChiakiAccountId(activeNumericId);

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'PS5 Control Hub',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
            ),
            actions: [
              IconButton(
                tooltip: 'Refresh installed apps & scan Wi-Fi',
                onPressed: () {
                  _detectInstalledRemoteApps();
                  s.scanForConsoles();
                },
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
            bottom: const PreferredSize(
              preferredSize: Size.fromHeight(2),
              child: CiLightbar(height: 2),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
            children: [
              // ────────── 1. Live PS5 Power & Status Card ──────────
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF281708), PsColors.card, Color(0xFF0A241A)],
                  ),
                  border: Border.all(
                    color: (ps5?.isAwake ?? false)
                        ? PsColors.ciGreen.withValues(alpha: 0.55)
                        : PsColors.ciOrange.withValues(alpha: 0.4),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Icon(
                            Icons.tv_rounded,
                            size: 26,
                            color: (ps5?.isAwake ?? false)
                                ? PsColors.ciGreenBright
                                : PsColors.ciOrange,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    child: Text(
                                      ps5?.hostType ?? 'PS5',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      ps5?.hostName ?? 'No PS5 Found on Wi-Fi',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                ps5 != null
                                    ? '${ps5.ip} · ${ps5.statusText}'
                                    : 'Connect phone & PS5 to the same Wi-Fi, then Scan',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: (ps5?.isAwake ?? false)
                                      ? PsColors.ciGreenBright
                                      : PsColors.ciOrangeSoft,
                                ),
                              ),
                              if (ps5 != null &&
                                  ps5.runningAppName.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  'Now Playing: ${ps5.runningAppName}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: (ps5 == null || _waking)
                                ? null
                                : () => _wakeAndRefresh(ps5),
                            style: FilledButton.styleFrom(
                              backgroundColor: PsColors.ciGreen,
                              foregroundColor: Colors.white,
                              disabledBackgroundColor:
                                  Colors.white.withValues(alpha: 0.08),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(99),
                              ),
                            ),
                            icon: _waking
                                ? const SizedBox(
                                    width: 15,
                                    height: 15,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(
                                    Icons.power_settings_new_rounded,
                                    size: 18,
                                  ),
                            label: Text(
                              _waking ? 'Waking PS5...' : 'Wake PS5',
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: s.scanningConsoles
                                ? null
                                : () => s.scanForConsoles(),
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(99),
                              ),
                            ),
                            icon: s.scanningConsoles
                                ? const SizedBox(
                                    width: 15,
                                    height: 15,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.black,
                                    ),
                                  )
                                : const Icon(Icons.radar_rounded, size: 18),
                            label: Text(
                              s.scanningConsoles ? 'Scanning...' : 'Scan Wi-Fi',
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (s.lastConsoleMessage != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        s.lastConsoleMessage!,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFFD1FAE5),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // ────────── 2. Full PS5 Controller & Screen Stream Launchers ──────────
              const Text(
                'Full PS5 Controller & Remote Play',
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Launch a full encrypted PS5 controller & live screen stream in 1 tap. Chiaki-ng is 100% free and works in Côte d’Ivoire without Play Store restrictions.',
                style: TextStyle(
                  fontSize: 12,
                  color: PsColors.textMuted,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),

              ...RemoteAppLauncher.ps5RemoteApps.map((app) {
                final installedPkg = _installedPackages[app.name];
                final isInstalled = installedPkg != null;
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: PsColors.card,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isInstalled
                          ? PsColors.ciGreen.withValues(alpha: 0.45)
                          : PsColors.border,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: (isInstalled
                                  ? PsColors.ciGreen
                                  : PsColors.ciOrange)
                              .withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Icon(
                          Icons.sports_esports_rounded,
                          color: isInstalled
                              ? PsColors.ciGreenBright
                              : PsColors.ciOrange,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  app.name,
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 1.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isInstalled
                                        ? PsColors.ciGreen.withValues(alpha: 0.2)
                                        : Colors.white10,
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: Text(
                                    isInstalled ? 'Installed' : app.badge,
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800,
                                      color: isInstalled
                                          ? PsColors.ciGreenBright
                                          : PsColors.ciOrangeSoft,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              app.subtitle,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: PsColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: _checkingApps
                            ? null
                            : () async {
                                if (isInstalled) {
                                  await RemoteAppLauncher.launchPackage(
                                    installedPkg,
                                  );
                                } else {
                                  await _openUrl(app.downloadUrl);
                                }
                              },
                        style: FilledButton.styleFrom(
                          backgroundColor: isInstalled
                              ? PsColors.ciGreen
                              : PsColors.ciOrange,
                          foregroundColor:
                              isInstalled ? Colors.white : Colors.black,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 9,
                          ),
                          minimumSize: Size.zero,
                        ),
                        child: Text(
                          isInstalled ? 'Launch' : 'Get App',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),

              const SizedBox(height: 16),

              // ────────── 3. Chiaki-ng PS5 Account ID (Base64) Auto-Helper ──────────
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: PsColors.card,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: PsColors.ciOrange.withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.vpn_key_rounded,
                          size: 18,
                          color: PsColors.ciOrange,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'PS5 Chiaki-ng Account ID (Base64)',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'When pairing your PS5 inside Chiaki-ng, paste this Base64 Account ID along with the 8-digit code shown on your PS5.',
                      style: TextStyle(
                        fontSize: 12,
                        color: PsColors.textMuted,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _manualAccountIdCtrl,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: 'Numeric PSN Account ID (auto-filled on PSN Sync)',
                        hintText: 'Link PSN via NPSSO or enter numeric ID',
                        suffixIcon: !s.isPsnLinked
                            ? TextButton(
                                onPressed: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => PsnLinkScreen(state: s),
                                  ),
                                ),
                                child: const Text(
                                  'Link PSN',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    color: PsColors.ciOrange,
                                  ),
                                ),
                              )
                            : null,
                      ),
                    ),
                    if (chiakiBase64 != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: PsColors.bg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: PsColors.ciGreen.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'READY FOR CHIAKI-NG:',
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800,
                                      color: PsColors.ciGreenBright,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  SelectableText(
                                    chiakiBase64,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            FilledButton.icon(
                              onPressed: () async {
                                await Clipboard.setData(
                                  ClipboardData(text: chiakiBase64),
                                );
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Copied Chiaki-ng Base64 Account ID!',
                                      ),
                                    ),
                                  );
                                }
                              },
                              style: FilledButton.styleFrom(
                                backgroundColor: PsColors.ciGreen,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                              ),
                              icon: const Icon(Icons.copy_rounded, size: 15),
                              label: const Text(
                                'Copy',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // ────────── 4. Quick PS5 Actions & Setup Checklist ──────────
              const Text(
                'PS5 Remote Actions',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _actionTile(
                      icon: Icons.download_for_offline_rounded,
                      title: 'Download to PS5',
                      sub: 'Official Web Library',
                      color: PsColors.ciGreen,
                      onTap: () => _openUrl('https://library.playstation.com'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _actionTile(
                      icon: Icons.devices_other_rounded,
                      title: 'PS5 Devices & IP',
                      sub: 'Manage / Add IP',
                      color: PsColors.ciOrange,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => PsnLinkScreen(state: s),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: PsColors.cardAlt,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: PsColors.border),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PS5 Setup Checklist (One-Time)',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 8),
                    _ChecklistStep(
                      num: '1',
                      text:
                          'On PS5: Settings > System > Remote Play > Enable Remote Play.',
                    ),
                    _ChecklistStep(
                      num: '2',
                      text:
                          'On PS5: Settings > System > Power Saving > Rest Mode > Enable "Stay Connected to the Internet" & "Enable Turning On PS5 from Network".',
                    ),
                    _ChecklistStep(
                      num: '3',
                      text:
                          'Install Chiaki-ng above, tap your PS5, paste your Base64 Account ID, and enter the 8-digit code from PS5 > Remote Play > Link Device.',
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _actionTile({
    required IconData icon,
    required String title,
    required String sub,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: PsColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: PsColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            Text(
              sub,
              style: const TextStyle(fontSize: 11, color: PsColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChecklistStep extends StatelessWidget {
  final String num;
  final String text;
  const _ChecklistStep({required this.num, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 20,
            height: 20,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: PsColors.ciOrange,
            ),
            child: Text(
              num,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w900,
                color: Colors.black,
              ),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFFCBD5E1),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
