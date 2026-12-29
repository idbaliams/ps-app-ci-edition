import 'package:flutter/material.dart';
import '../data/ci_seed_data.dart';
import '../models/ps_models.dart';
import '../services/app_state.dart';
import '../theme/ps_theme.dart';
import '../widgets/ps_widgets.dart';
import 'psn_link_screen.dart';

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

  @override
  Widget build(BuildContext context) {
    final s = state;
    final trendingGames = kStoreCatalog
        .where((g) => g.popularInCI && g.category == 'game')
        .take(4)
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        // ─── Hero Profile & PSN/Console Quick Banner ───
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0E3A7E), Color(0xFF121A2E), PsColors.bg],
            ),
            border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const CiFlagBadge(label: 'PS App · Côte d’Ivoire'),
                  const Spacer(),
                  if (s.isPsnLinked)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: PsColors.online.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.circle, size: 7, color: PsColors.online),
                          SizedBox(width: 5),
                          Text(
                            'PSN Synced',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: PsColors.online,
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
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: PsColors.psBlue,
                    backgroundImage: (s.psnAccount?.avatarUrl.isNotEmpty ?? false)
                        ? NetworkImage(s.psnAccount!.avatarUrl)
                        : null,
                    child: (s.psnAccount?.avatarUrl.isEmpty ?? true)
                        ? Text(
                            s.activeOnlineId.substring(0, 2).toUpperCase(),
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.activeOnlineId,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${s.localConsole} · ${s.localStoreRegion} Store · ${s.localCity}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFFBAE6FD),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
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
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => PsnLinkScreen(state: s),
                          ),
                        );
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: PsColors.psBlue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                      icon: Icon(
                        s.isPsnLinked
                            ? Icons.sync_rounded
                            : Icons.link_rounded,
                        size: 17,
                      ),
                      label: Text(
                        s.isPsnLinked
                            ? 'PSN & Console'
                            : 'Link PSN / Console',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: s.scanningConsoles
                        ? null
                        : () async {
                            final count = await s.scanForConsoles();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    count > 0
                                        ? 'Found $count PlayStation console on Wi-Fi!'
                                        : (s.lastConsoleMessage ??
                                            'No console found on Wi-Fi.'),
                                  ),
                                ),
                              );
                            }
                          },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(
                        color: Colors.white.withValues(alpha: 0.25),
                      ),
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
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // ─── Connected Console Quick Card ───
        if (s.consoles.isNotEmpty) ...[
          _sectionHeader(
            'My PlayStation Console (Wi-Fi)',
            actionLabel: 'Manage',
            onAction: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => PsnLinkScreen(state: s)),
            ),
          ),
          const SizedBox(height: 8),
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
          const SizedBox(height: 14),
        ],

        // ─── Trophy Ring ───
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

        // ─── Recently Played (PSN Synced first, else Local) ───
        _sectionHeader(
          s.psnTitles.isNotEmpty ? 'Recently Played (PSN Live)' : 'Recently Played',
          actionLabel: 'View Library',
          onAction: () => onSwitchTab(3),
        ),
        const SizedBox(height: 10),
        if (s.psnTitles.isNotEmpty)
          ...s.psnTitles.take(4).map(
                (t) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: PsColors.card,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: PsColors.border),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: t.iconUrl.isNotEmpty
                            ? Image.network(
                                t.iconUrl,
                                width: 52,
                                height: 52,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => _fallbackIcon(),
                              )
                            : _fallbackIcon(),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t.titleName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${t.platform} · ${t.earnedTotal}/${t.definedTotal} Trophies',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: PsColors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(99),
                              child: LinearProgressIndicator(
                                value: t.progress / 100.0,
                                minHeight: 5,
                                backgroundColor: Colors.white12,
                                valueColor: const AlwaysStoppedAnimation(
                                  PsColors.psElectric,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${t.progress}%',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                          color: PsColors.psElectric,
                        ),
                      ),
                    ],
                  ),
                ),
              )
        else if (s.localLibrary.isNotEmpty)
          ...s.localLibrary.take(3).map(
                (g) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: PsColors.card,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: PsColors.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          gradient: LinearGradient(
                            colors: [Color(g.accentFrom), Color(g.accentTo)],
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          g.platform,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              g.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${g.hoursPlayed}h · ${g.trophiesEarned}/${g.trophiesTotal} Trophies',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: PsColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${g.progressPercent}%',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: PsColors.psElectric,
                        ),
                      ),
                    ],
                  ),
                ),
              )
        else
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: PsColors.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: PsColors.border),
            ),
            child: Column(
              children: [
                const Text(
                  'Link your PSN account via NPSSO to pull your real PS5/PS4 games & Trophies, or add titles from PS Store CI.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.5, color: PsColors.textMuted),
                ),
                const SizedBox(height: 10),
                FilledButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => PsnLinkScreen(state: s)),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: PsColors.psBlue,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Link Real PSN Account'),
                ),
              ],
            ),
          ),

        const SizedBox(height: 18),

        // ─── Trending in Côte d'Ivoire ───
        _sectionHeader(
          'Trending in Côte d’Ivoire (FCFA)',
          actionLabel: 'PS Store',
          onAction: () => onSwitchTab(2),
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: trendingGames.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.92,
          ),
          itemBuilder: (context, idx) {
            final g = trendingGames[idx];
            return InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => onOpenStoreItem(g),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: PsColors.card,
                  borderRadius: BorderRadius.circular(20),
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
                    const SizedBox(height: 7),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              s.formatStorePrice(g),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 12.5,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            size: 16,
                            color: PsColors.psElectric,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _fallbackIcon() => Container(
        width: 52,
        height: 52,
        color: PsColors.psDeep,
        child: const Icon(Icons.sports_esports_rounded, color: Colors.white70),
      );

  Widget _sectionHeader(
    String title, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: PsColors.psElectric,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              actionLabel,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
      ],
    );
  }
}
