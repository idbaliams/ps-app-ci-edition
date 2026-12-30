import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../l10n/app_localizations.dart';
import '../models/ps_models.dart';
import '../services/app_state.dart';
import '../services/console_discovery_service.dart';
import '../services/remote_app_launcher.dart';
import '../theme/ps_theme.dart';
import '../widgets/ps_widgets.dart';

class ConsoleControlScreen extends StatefulWidget {
  final AppState state;
  const ConsoleControlScreen({super.key, required this.state});

  @override
  State<ConsoleControlScreen> createState() => _ConsoleControlScreenState();
}

class _ConsoleControlScreenState extends State<ConsoleControlScreen> {
  final Map<String, String?> _installedPackages = {};
  final _ipCtrl = TextEditingController();
  final _consoleNameCtrl = TextEditingController();
  final _wakeCredCtrl = TextEditingController();
  final _numericIdCtrl = TextEditingController();
  String _manualType = 'PS5';
  bool _checkingApps = true;
  bool _waking = false;

  @override
  void initState() {
    super.initState();
    _wakeCredCtrl.text = widget.state.wakeCredential;
    _detectInstalledRemoteApps();
  }

  @override
  void dispose() {
    _ipCtrl.dispose();
    _consoleNameCtrl.dispose();
    _wakeCredCtrl.dispose();
    _numericIdCtrl.dispose();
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
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  Future<void> _wakeAndRefresh(
    DiscoveredConsole console,
    AppLocalizations l10n,
  ) async {
    setState(() => _waking = true);
    final result = await widget.state.wakeConsole(console);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(localizedWakeMessage(result, console, l10n)),
        ),
      );
    }
    if (result.status == WakeResultStatus.sent) {
      await Future<void>.delayed(const Duration(seconds: 3));
      await widget.state.scanForConsoles(directIp: console.ip);
    }
    if (mounted) {
      setState(() => _waking = false);
    }
  }

  String _remoteAppSubtitle(RemoteAppId id, AppLocalizations l10n) {
    switch (id) {
      case RemoteAppId.chiaki:
        return l10n.remoteChiakiSub;
      case RemoteAppId.pxplay:
        return l10n.remotePxplaySub;
      case RemoteAppId.remoteplay:
        return l10n.remoteSonySub;
    }
  }

  String _remoteAppBadge(RemoteAppId id, AppLocalizations l10n) {
    switch (id) {
      case RemoteAppId.chiaki:
        return l10n.remoteChiakiBadge;
      case RemoteAppId.pxplay:
        return l10n.remotePxplayBadge;
      case RemoteAppId.remoteplay:
        return l10n.remoteSonyBadge;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final s = widget.state;
        final console = s.consoles.isNotEmpty ? s.consoles.first : null;
        final chiakiBase64 =
            RemoteAppLauncher.computeChiakiAccountId(_numericIdCtrl.text);

        return Scaffold(
          appBar: AppBar(
            title: Text(
              l10n.consoleControlHub,
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
            ),
            actions: [
              IconButton(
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
              // ────────── 1. Live Wi-Fi Console Status & Wake ──────────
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
                    color: (console?.isAwake ?? false)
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
                            color: (console?.isAwake ?? false)
                                ? PsColors.ciGreenBright
                                : PsColors.ciOrange,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                console?.hostName ?? l10n.noConsoleFound,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                console != null
                                    ? '${console.ip} · ${localizedConsoleStatus(console, l10n)}'
                                    : l10n.scanPrompt,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: (console?.isAwake ?? false)
                                      ? PsColors.ciGreenBright
                                      : PsColors.ciOrangeSoft,
                                ),
                              ),
                              if (console != null &&
                                  console.runningAppName.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  l10n.consoleRunningApp(console.runningAppName),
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
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: (console == null || _waking)
                                ? null
                                : () => _wakeAndRefresh(console, l10n),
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
                              _waking ? l10n.wakingConsole : l10n.wakeConsole,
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
                              s.scanningConsoles ? l10n.scanning : l10n.scanWifi,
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

              // ────────── 2. Full Controller & Remote Play Launchers ──────────
              Text(
                l10n.remotePlayNoticeTitle,
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.remotePlayNoticeBody,
                style: const TextStyle(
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
                                Flexible(
                                  child: Text(
                                    app.name,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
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
                                    isInstalled
                                        ? l10n.installedBadge
                                        : _remoteAppBadge(app.id, l10n),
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
                              _remoteAppSubtitle(app.id, l10n),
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
                          isInstalled ? l10n.launchBtn : l10n.getAppBtn,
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

              const SizedBox(height: 10),

              // ────────── 3. Expandable Advanced Settings (Encrypted 8-hex key) ──────────
              Container(
                decoration: BoxDecoration(
                  color: PsColors.card,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: PsColors.border),
                ),
                child: ExpansionTile(
                  shape: const Border(),
                  collapsedShape: const Border(),
                  leading: const Icon(
                    Icons.tune_rounded,
                    color: PsColors.ciOrange,
                  ),
                  title: Text(
                    l10n.advancedSettingsTitle,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  subtitle: Text(
                    l10n.advancedSettingsSub,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: PsColors.textMuted,
                    ),
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    Text(
                      l10n.advancedHexExplain,
                      style: const TextStyle(
                        fontSize: 12,
                        color: PsColors.textMuted,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextField(
                            controller: _ipCtrl,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: l10n.consoleIpLabel,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: DropdownButtonFormField<String>(
                            initialValue: _manualType,
                            dropdownColor: PsColors.surface,
                            items: const [
                              DropdownMenuItem(value: 'PS5', child: Text('PS5')),
                              DropdownMenuItem(value: 'PS4', child: Text('PS4')),
                            ],
                            onChanged: (v) {
                              if (v != null) setState(() => _manualType = v);
                            },
                            decoration: InputDecoration(
                              labelText: l10n.fieldConsoleType,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _consoleNameCtrl,
                      decoration: InputDecoration(
                        labelText: l10n.consoleNameLabel,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _wakeCredCtrl,
                      maxLength: 8,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: l10n.wakeCredLabel,
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.save_rounded,
                              color: PsColors.ciGreenBright),
                          onPressed: () async {
                            await s.saveWakeCredential(_wakeCredCtrl.text);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(l10n.save)),
                              );
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: s.scanningConsoles
                                ? null
                                : () {
                                    if (_ipCtrl.text.trim().isEmpty) return;
                                    s.scanForConsoles(directIp: _ipCtrl.text);
                                  },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: PsColors.ciOrange,
                              side: BorderSide(
                                color: PsColors.ciOrange.withValues(alpha: 0.5),
                              ),
                            ),
                            child: Text(l10n.probeIp),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: FilledButton(
                            onPressed: () async {
                              if (_ipCtrl.text.trim().isEmpty) return;
                              await s.addManualConsole(
                                ip: _ipCtrl.text,
                                name: _consoleNameCtrl.text,
                                type: _manualType,
                              );
                              await s.saveWakeCredential(_wakeCredCtrl.text);
                              _ipCtrl.clear();
                              _consoleNameCtrl.clear();
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: PsColors.ciOrange,
                              foregroundColor: Colors.black,
                            ),
                            child: Text(
                              l10n.saveConsole,
                              style: const TextStyle(fontWeight: FontWeight.w900),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24, color: PsColors.border),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l10n.chiakiHelperTitle,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.chiakiHelperSub,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: PsColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _numericIdCtrl,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: l10n.numericIdLabel,
                      ),
                    ),
                    if (chiakiBase64 != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: SelectableText(
                              chiakiBase64,
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                color: PsColors.ciGreenBright,
                              ),
                            ),
                          ),
                          FilledButton(
                            onPressed: () async {
                              await Clipboard.setData(
                                ClipboardData(text: chiakiBase64),
                              );
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(l10n.copiedMsg)),
                                );
                              }
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: PsColors.ciGreen,
                              foregroundColor: Colors.white,
                            ),
                            child: Text(l10n.copyBtn),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: PsColors.cardAlt,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: PsColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.setupChecklistTitle,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _ChecklistStep(num: '1', text: l10n.step1),
                    _ChecklistStep(num: '2', text: l10n.step2),
                    _ChecklistStep(num: '3', text: l10n.step3),
                  ],
                ),
              ),
            ],
          ),
        );
      },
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
