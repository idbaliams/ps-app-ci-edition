import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/app_state.dart';
import '../theme/ps_theme.dart';
import '../widgets/ps_widgets.dart';

class PsnLinkScreen extends StatefulWidget {
  final AppState state;
  const PsnLinkScreen({super.key, required this.state});

  @override
  State<PsnLinkScreen> createState() => _PsnLinkScreenState();
}

class _PsnLinkScreenState extends State<PsnLinkScreen> {
  final _npssoCtrl = TextEditingController();
  final _ipCtrl = TextEditingController();
  final _consoleNameCtrl = TextEditingController();
  final _wakeCredCtrl = TextEditingController();
  String _manualConsoleType = 'PS5';

  @override
  void dispose() {
    _npssoCtrl.dispose();
    _ipCtrl.dispose();
    _consoleNameCtrl.dispose();
    _wakeCredCtrl.dispose();
    super.dispose();
  }

  Future<void> _openExternalUrl(String url) async {
    final uri = Uri.parse(url);
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Open this URL in your browser: $url')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final s = widget.state;
        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'PSN Account & Console Link',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 36),
            children: [
              // ────────── Section 1: Real PSN NPSSO Linking ──────────
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF132445), PsColors.card],
                  ),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: PsColors.psElectric.withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: PsColors.psBlue,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.verified_user_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Real PSN Sync (NPSSO)',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                s.isPsnLinked
                                    ? 'Connected as ${s.psnAccount!.onlineId}'
                                    : 'Sync live Trophies, Games & Friends safely',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: s.isPsnLinked
                                      ? PsColors.online
                                      : PsColors.textMuted,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'We never ask for your PSN password. Sign in directly on Sony’s official site in your browser, copy your NPSSO session code, and paste it below.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFFCBD5E1),
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Step 1 & 2 buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                _openExternalUrl('https://www.playstation.com/'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: PsColors.border),
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(Icons.open_in_browser_rounded, size: 17),
                            label: const Text(
                              '1. Sony Sign-In',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _openExternalUrl(
                              'https://ca.account.sony.com/api/v1/ssocookie',
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: PsColors.psElectric,
                              side: BorderSide(
                                color: PsColors.psElectric.withValues(alpha: 0.5),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(Icons.key_rounded, size: 17),
                            label: const Text(
                              '2. Get NPSSO',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    TextField(
                      controller: _npssoCtrl,
                      maxLines: 2,
                      style: const TextStyle(fontSize: 12.5, color: Colors.white),
                      decoration: InputDecoration(
                        labelText: '3. Paste NPSSO code or {"npsso":"..."} JSON',
                        labelStyle: const TextStyle(fontSize: 12),
                        suffixIcon: IconButton(
                          tooltip: 'Paste from clipboard',
                          icon: const Icon(Icons.content_paste_rounded, size: 19),
                          onPressed: () async {
                            final data = await Clipboard.getData('text/plain');
                            if (data?.text != null) {
                              _npssoCtrl.text = data!.text!;
                            }
                          },
                        ),
                      ),
                    ),

                    if (s.lastPsnError != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.redAccent.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Text(
                          s.lastPsnError!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFFFCA5A5),
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: s.syncingPsn
                                ? null
                                : () async {
                                    final ok = await s.linkPsnWithNpsso(
                                      _npssoCtrl.text,
                                    );
                                    if (ok && context.mounted) {
                                      _npssoCtrl.clear();
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Linked & synced ${s.psnAccount!.onlineId} (${s.psnTitles.length} games, ${s.psnFriends.length} friends)!',
                                          ),
                                        ),
                                      );
                                    }
                                  },
                            style: FilledButton.styleFrom(
                              backgroundColor: PsColors.psBlue,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(99),
                              ),
                            ),
                            icon: s.syncingPsn
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.sync_rounded, size: 18),
                            label: Text(
                              s.syncingPsn
                                  ? 'Syncing with Sony PSN...'
                                  : 'Link & Sync PSN',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                        ),
                        if (s.isPsnLinked) ...[
                          const SizedBox(width: 8),
                          IconButton.filledTonal(
                            tooltip: 'Re-sync PSN now',
                            onPressed: s.syncingPsn
                                ? null
                                : () async {
                                    final ok = await s.refreshPsnSync();
                                    if (ok && context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('PSN data refreshed!'),
                                        ),
                                      );
                                    }
                                  },
                            icon: const Icon(Icons.refresh_rounded),
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            tooltip: 'Unlink PSN',
                            onPressed: () => s.unlinkPsn(),
                            icon: const Icon(
                              Icons.link_off_rounded,
                              color: Colors.redAccent,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // ────────── Section 2: Native LAN PS4 / PS5 Discovery & Wake ──────────
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: PsColors.card,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: PsColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: PsColors.psElectric.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.wifi_tethering_rounded,
                            color: PsColors.psElectric,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'PS5 & PS4 Console Link (Wi-Fi LAN)',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15.5,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                'UDP DDP Discovery (9302 / 987) & Rest Mode Wake',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: PsColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Connect your phone to the same Wi-Fi network as your PS5 or PS4. Enable "Enable Turning On PS5/PS4 from Network" in console Power Saving settings to wake it from Rest Mode.',
                      style: TextStyle(
                        fontSize: 12,
                        color: PsColors.textMuted,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 14),

                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: s.scanningConsoles
                            ? null
                            : () => s.scanForConsoles(),
                        style: FilledButton.styleFrom(
                          backgroundColor: PsColors.psElectric,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                        icon: s.scanningConsoles
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.black,
                                ),
                              )
                            : const Icon(Icons.radar_rounded, size: 19),
                        label: Text(
                          s.scanningConsoles
                              ? 'Scanning Wi-Fi for PS5 / PS4...'
                              : 'Scan Wi-Fi for PS5 / PS4',
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 13.5,
                          ),
                        ),
                      ),
                    ),

                    if (s.lastConsoleMessage != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: PsColors.psBlue.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          s.lastConsoleMessage!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFFBAE6FD),
                          ),
                        ),
                      ),
                    ],

                    if (s.consoles.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      const Text(
                        'DISCOVERED / SAVED CONSOLES',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                          color: PsColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...s.consoles.map(
                        (c) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: ConsoleTileCard(
                            console: c,
                            onWake: () async {
                              final msg = await s.wakeConsole(
                                c,
                                userCredential: _wakeCredCtrl.text,
                              );
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(msg)),
                                );
                              }
                            },
                            onRemove: () => s.removeConsole(c),
                          ),
                        ),
                      ),
                    ],

                    const Divider(height: 28, color: PsColors.border),
                    const Text(
                      'Add Console Manually by IP (if router blocks broadcast)',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextField(
                            controller: _ipCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              hintText: '192.168.1.45',
                              labelText: 'Console IP',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: DropdownButtonFormField<String>(
                            value: _manualConsoleType,
                            dropdownColor: PsColors.surface,
                            items: const [
                              DropdownMenuItem(value: 'PS5', child: Text('PS5')),
                              DropdownMenuItem(value: 'PS4', child: Text('PS4')),
                            ],
                            onChanged: (v) {
                              if (v != null) {
                                setState(() => _manualConsoleType = v);
                              }
                            },
                            decoration: const InputDecoration(labelText: 'Type'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _consoleNameCtrl,
                      decoration: const InputDecoration(
                        hintText: 'Living Room PS5',
                        labelText: 'Console Label (optional)',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _wakeCredCtrl,
                      decoration: const InputDecoration(
                        hintText: 'Optional PSN Wake Credential (hex)',
                        labelText: 'User Credential (optional)',
                      ),
                    ),
                    const SizedBox(height: 10),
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
                              foregroundColor: PsColors.psElectric,
                              side: BorderSide(
                                color: PsColors.psElectric.withValues(alpha: 0.5),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(99),
                              ),
                            ),
                            child: const Text('Probe IP'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: FilledButton(
                            onPressed: () {
                              if (_ipCtrl.text.trim().isEmpty) return;
                              s.addManualConsole(
                                ip: _ipCtrl.text,
                                name: _consoleNameCtrl.text,
                                type: _manualConsoleType,
                              );
                              _ipCtrl.clear();
                              _consoleNameCtrl.clear();
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: PsColors.psBlue,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(99),
                              ),
                            ),
                            child: const Text('Save Console'),
                          ),
                        ),
                      ],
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
}
