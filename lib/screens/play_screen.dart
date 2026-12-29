import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/ci_seed_data.dart';
import '../models/ps_models.dart';
import '../services/app_state.dart';
import '../theme/ps_theme.dart';
import '../widgets/ps_widgets.dart';
import 'console_control_screen.dart';
import 'psn_link_screen.dart';
import 'social_screen.dart';

class PlayScreen extends StatelessWidget {
  final AppState state;
  final void Function(int tabIndex) onSwitchTab;
  final void Function(StoreItem item) onOpenStoreItem;

  const PlayScreen({
    super.key,
    required this.state,
    required this.onSwitchTab,
    required this.onOpenStoreItem,
  });

  Future<void> _openWebLibrary(BuildContext context) async {
    final uri = Uri.parse('https://library.playstation.com');
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Open https://library.playstation.com in your browser'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = state;
    final trendingGames = kStoreCatalog
        .where((g) => g.popularInCI && g.category == 'game')
        .take(6)
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        // ─── Official PS App Style Recently Played Horizontal Carousel ───
        Row(
          children: [
            const Text(
              'Recently Played',
              style: TextStyle(
                fontSize: 18,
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
              child: const Text(
                'Game Library',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (s.psnTitles.isNotEmpty)
          SizedBox(
            height: 196,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: s.psnTitles.take(10).length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (ctx, idx) {
                final t = s.psnTitles[idx];
                return InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => _openPsnGameHub(context, t),
                  child: SizedBox(
                    width: 146,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: t.iconUrl.isNotEmpty
                                  ? Image.network(
                                      t.iconUrl,
                                      width: 146,
                                      height: 146,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) =>
                                          _fallbackTile(t.platform),
                                    )
                                  : _fallbackTile(t.platform),
                            ),
                            Positioned(
                              left: 8,
                              top: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.72),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  t.platform,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              right: 8,
                              bottom: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: PsColors.ciOrange,
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Text(
                                  '${t.progress}%',
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          t.titleName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            height: 1.2,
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
          // Official-style onboarding card when PSN not yet linked
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF281808), PsColors.card, Color(0xFF0A241A)],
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
                        'assets/ps_ci_icon.png',
                        width: 44,
                        height: 44,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Connect Your PSN & Console',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Sync live Trophies, Games, Friends & Wake PS5/PS4',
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
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => PsnLinkScreen(state: s),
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
                        icon: const Icon(Icons.link_rounded, size: 17),
                        label: const Text(
                          'Link PSN Account',
                          style: TextStyle(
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
                      label: const Text(
                        'Scan Wi-Fi',
                        style: TextStyle(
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

        const SizedBox(height: 16),

        // ─── Official-Style Quick Actions Strip (Console + Remote Download) ───
        Row(
          children: [
            Expanded(
              child: _quickPill(
                icon: Icons.download_for_offline_rounded,
                label: 'Download to Console',
                sublabel: 'PS Web Library',
                accent: PsColors.ciGreen,
                onTap: () => _openWebLibrary(context),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _quickPill(
                icon: Icons.gamepad_rounded,
                label: 'PS5 Control Hub',
                sublabel: s.consoles.isNotEmpty
                    ? '${s.consoles.first.hostName} · Wake'
                    : 'Wake & Remote Play',
                accent: PsColors.ciOrange,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ConsoleControlScreen(state: s),
                  ),
                ),
              ),
            ),
          ],
        ),

        if (s.consoles.isNotEmpty) ...[
          const SizedBox(height: 12),
          ConsoleTileCard(
            console: s.consoles.first,
            onWake: () async {
              final msg = await s.wakeConsole(s.consoles.first);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(msg)),
                );
              }
            },
          ),
        ],

        const SizedBox(height: 16),

        // ─── Trophy Progress Card ───
        TrophySummaryCard(
          level: s.displayTrophyLevel,
          progress: s.psnAccount?.progress ?? 64,
          platinum: s.displayPlatinum,
          gold: s.displayGold,
          silver: s.displaySilver,
          bronze: s.displayBronze,
          isRealSynced: s.isPsnLinked,
        ),

        const SizedBox(height: 18),

        // ─── Friends Online Strip (Like Official PS App) ───
        Row(
          children: [
            Text(
              'Friends (${s.psnFriends.where((f) => f.isOnline).length} Online)',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => SocialScreen(state: s, initialTab: 0),
                ),
              ),
              style: TextButton.styleFrom(
                foregroundColor: PsColors.ciOrange,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'View All',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (s.psnFriends.isNotEmpty)
          SizedBox(
            height: 86,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: s.psnFriends.take(10).length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (_, idx) {
                final f = s.psnFriends[idx];
                return SizedBox(
                  width: 66,
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          CircleAvatar(
                            radius: 25,
                            backgroundColor: PsColors.card,
                            backgroundImage: f.avatarUrl.isNotEmpty
                                ? NetworkImage(f.avatarUrl)
                                : null,
                            child: f.avatarUrl.isEmpty
                                ? Text(
                                    f.onlineId.substring(0, 2).toUpperCase(),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  )
                                : null,
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: f.isOnline
                                    ? PsColors.ciGreenBright
                                    : Colors.blueGrey,
                                border: Border.all(
                                  color: PsColors.bg,
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        f.onlineId,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          )
        else
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => SocialScreen(state: s, initialTab: 1),
              ),
            ),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: PsColors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: PsColors.border),
              ),
              child: const Row(
                children: [
                  Icon(Icons.groups_rounded, color: PsColors.ciOrange),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Join Côte d’Ivoire Parties or link PSN to see online friends',
                      style: TextStyle(fontSize: 12.5, color: PsColors.textMuted),
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: PsColors.textMuted),
                ],
              ),
            ),
          ),

        const SizedBox(height: 18),

        // ─── Trending in Côte d'Ivoire (FCFA) ───
        Row(
          children: [
            const Text(
              'Popular in Côte d’Ivoire',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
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
              child: const Text(
                'PS Store',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 178,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: trendingGames.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (_, idx) {
              final g = trendingGames[idx];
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

  Widget _fallbackTile(String platform) => Container(
        width: 146,
        height: 146,
        color: PsColors.card,
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.sports_esports_rounded,
                size: 38, color: PsColors.ciOrange),
            const SizedBox(height: 4),
            Text(platform, style: const TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
      );

  void _openPsnGameHub(BuildContext context, PsnTrophyTitle t) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: PsColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: t.iconUrl.isNotEmpty
                      ? Image.network(
                          t.iconUrl,
                          width: 64,
                          height: 64,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => _fallbackTile(t.platform),
                        )
                      : _fallbackTile(t.platform),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.titleName,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${t.platform} · ${t.progress}% Complete (${t.earnedTotal}/${t.definedTotal} Trophies)',
                        style: const TextStyle(
                          fontSize: 12,
                          color: PsColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  _openWebLibrary(context);
                },
                style: FilledButton.styleFrom(
                  backgroundColor: PsColors.ciGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                icon: const Icon(Icons.download_for_offline_rounded),
                label: const Text(
                  'Download to Console (PS Web Library)',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
