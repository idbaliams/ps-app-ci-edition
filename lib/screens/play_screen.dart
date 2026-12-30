import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../l10n/app_localizations.dart';
import '../models/ps_models.dart';
import '../services/app_state.dart';
import '../theme/ps_theme.dart';
import '../widgets/ps_widgets.dart';
import 'console_control_screen.dart';

class PlayScreen extends StatelessWidget {
  final AppState state;
  final void Function(int tabIndex) onSwitchTab;
  final void Function(StoreItem item) onOpenStoreItem;
  final VoidCallback onEditProfile;

  const PlayScreen({
    super.key,
    required this.state,
    required this.onSwitchTab,
    required this.onOpenStoreItem,
    required this.onEditProfile,
  });

  Future<void> _openWebLibrary(BuildContext context) async {
    await launchUrl(
      Uri.parse('https://library.playstation.com'),
      mode: LaunchMode.externalApplication,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = state;
    final l10n = AppLocalizations.of(context)!;
    final popularGames = s.catalogItems
        .where((g) => g.popularInCI && g.category == 'game')
        .take(6)
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        // ─── Transparent Remote Play & Unofficial Community Notice (Point 3 & 13) ───
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF281707), PsColors.card, Color(0xFF0A2319)],
            ),
            border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      'assets/ivoryplay_icon.png',
                      width: 42,
                      height: 42,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.remotePlayNoticeTitle,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.unofficialTag,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: PsColors.ciOrangeSoft,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              Text(
                l10n.remotePlayNoticeBody,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFFCBD5E1),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ConsoleControlScreen(state: s),
                        ),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                      icon: const Icon(Icons.gamepad_rounded, size: 17),
                      label: Text(
                        l10n.consoleControlHub,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: s.scanningConsoles
                        ? null
                        : () => s.scanForConsoles(),
                    style: FilledButton.styleFrom(
                      backgroundColor: PsColors.ciGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                    icon: s.scanningConsoles
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.radar_rounded, size: 17),
                    label: Text(
                      s.scanningConsoles ? l10n.scanning : l10n.scanWifi,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        if (s.consoles.isNotEmpty) ...[
          const SizedBox(height: 12),
          ConsoleTileCard(
            console: s.consoles.first,
            onWake: () async {
              final res = await s.wakeConsole(s.consoles.first);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      localizedWakeMessage(res, s.consoles.first, l10n),
                    ),
                  ),
                );
              }
            },
          ),
        ],

        const SizedBox(height: 14),

        // ─── Quick Actions Strip ───
        Row(
          children: [
            Expanded(
              child: _quickPill(
                icon: Icons.download_for_offline_rounded,
                label: l10n.downloadToConsole,
                sublabel: l10n.officialWebLibrary,
                accent: PsColors.ciGreen,
                onTap: () => _openWebLibrary(context),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _quickPill(
                icon: Icons.person_outline_rounded,
                label: s.gamerTag,
                sublabel: '${s.consoleModel} · ${s.city}',
                accent: PsColors.ciOrange,
                onTap: onEditProfile,
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // ─── Local Trophy Tracker Card ───
        TrophySummaryCard(
          level: s.trophyLevel,
          progress: 60,
          platinum: s.platinumCount,
          gold: s.goldCount,
          silver: s.silverCount,
          bronze: s.bronzeCount,
          isRealSynced: false,
        ),

        const SizedBox(height: 18),

        // ─── Recently Tracked Games ───
        Row(
          children: [
            Text(
              l10n.myTrackedGames,
              style: const TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: () => onSwitchTab(3),
              style: TextButton.styleFrom(
                foregroundColor: PsColors.ciOrange,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                l10n.viewAll,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (s.library.isNotEmpty)
          SizedBox(
            height: 158,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: s.library.take(8).length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (_, idx) {
                final g = s.library[idx];
                return InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => onSwitchTab(3),
                  child: Container(
                    width: 150,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: PsColors.card,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: PsColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 76,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            gradient: LinearGradient(
                              colors: [Color(g.accentFrom), Color(g.accentTo)],
                            ),
                          ),
                          padding: const EdgeInsets.all(8),
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Text(
                                g.platform,
                                style: const TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          g.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${g.hoursPlayed}h · ${g.progressPercent}%',
                          style: const TextStyle(
                            fontSize: 11,
                            color: PsColors.ciOrangeSoft,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: PsColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: PsColors.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.libraryEmpty,
                    style: const TextStyle(
                      fontSize: 12,
                      color: PsColors.textMuted,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton(
                  onPressed: () => onSwitchTab(2),
                  style: FilledButton.styleFrom(
                    backgroundColor: PsColors.ciOrange,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  child: Text(
                    l10n.tabStore,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ),

        const SizedBox(height: 18),

        // ─── Popular in Côte d'Ivoire (Live Catalog) ───
        Row(
          children: [
            Text(
              l10n.popularInCi,
              style: const TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: () => onSwitchTab(2),
              style: TextButton.styleFrom(
                foregroundColor: PsColors.ciOrange,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                l10n.tabStore,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 176,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: popularGames.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (_, idx) {
              final g = popularGames[idx];
              return InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => onOpenStoreItem(g),
                child: SizedBox(
                  width: 158,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: PsColors.card,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: PsColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: GameBoxArt(
                            title: g.title,
                            platforms: g.platforms,
                            accentFrom: g.accentFrom,
                            accentTo: g.accentTo,
                            badge: g.badge,
                            discountPercent: g.discountPercent,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          s.formatStorePrice(g),
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 20),

        // ─── Transparent Unofficial Disclaimer Footer (Point 3) ───
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: PsColors.cardAlt,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: PsColors.border),
          ),
          child: Text(
            l10n.unofficialDisclaimer,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              color: PsColors.textMuted,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  Widget _quickPill({
    required IconData icon,
    required String label,
    required String sublabel,
    required Color accent,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: PsColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: accent.withValues(alpha: 0.32)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, size: 18, color: accent),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    sublabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: PsColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
