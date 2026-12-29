import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/ps_models.dart';
import '../services/app_state.dart';
import '../theme/ps_theme.dart';
import 'psn_link_screen.dart';

class LibraryScreen extends StatefulWidget {
  final AppState state;
  final VoidCallback onOpenStore;

  const LibraryScreen({
    super.key,
    required this.state,
    required this.onOpenStore,
  });

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  String _filter = 'psn'; // psn | all | playing | owned | completed | wishlist

  Future<void> _openRemoteDownload(BuildContext context, [String? title]) async {
    final uri = Uri.parse('https://library.playstation.com');
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            title != null
                ? 'Open library.playstation.com to download $title to your console'
                : 'Open https://library.playstation.com in your browser',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final showPsn = _filter == 'psn' && s.psnTitles.isNotEmpty;

    final filteredLocal = _filter == 'all' || _filter == 'psn'
        ? s.localLibrary
        : s.localLibrary.where((g) => g.status == _filter).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Game Library',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
            if (s.isPsnLinked)
              IconButton.filledTonal(
                tooltip: 'Sync PSN Library',
                onPressed: s.syncingPsn ? null : () => s.refreshPsnSync(),
                icon: s.syncingPsn
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.sync_rounded),
              ),
          ],
        ),
        const SizedBox(height: 10),

        // Official Remote Download Banner
        InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => _openRemoteDownload(context),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  PsColors.ciGreen.withValues(alpha: 0.25),
                  PsColors.card,
                ],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: PsColors.ciGreen.withValues(alpha: 0.45),
              ),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.download_for_offline_rounded,
                  color: PsColors.ciGreenBright,
                  size: 26,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Download to Console (PS Web Library)',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'Send owned PS5/PS4 games straight to your console in Rest Mode',
                        style: TextStyle(
                          fontSize: 11,
                          color: PsColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.open_in_new_rounded,
                    size: 18, color: PsColors.ciGreenBright),
              ],
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Official PS App style Played / Purchased Pill Strip
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _chip('psn', 'Played (${s.psnTitles.length})'),
              const SizedBox(width: 8),
              _chip('all', 'Purchased / All (${s.localLibrary.length})'),
              const SizedBox(width: 8),
              _chip('playing', 'Playing'),
              const SizedBox(width: 8),
              _chip('wishlist', 'Wishlist'),
            ],
          ),
        ),
        const SizedBox(height: 14),

        if (_filter == 'psn' && s.psnTitles.isEmpty)
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: PsColors.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: PsColors.border),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.emoji_events_rounded,
                  size: 40,
                  color: PsColors.ciOrange,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Sync Your Played PSN Games',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Link your PlayStation account via NPSSO to pull all your PS5 & PS4 games and live trophy progress.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.5, color: PsColors.textMuted),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => PsnLinkScreen(state: s)),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                  ),
                  icon: const Icon(Icons.link_rounded, size: 18),
                  label: const Text(
                    'Link PSN via NPSSO',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          )
        else if (showPsn)
          ...s.psnTitles.map(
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
                            width: 56,
                            height: 56,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => _fallback(),
                          )
                        : _fallback(),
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
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${t.platform} · ${t.progress}% · P:${t.earnedPlatinum} G:${t.earnedGold} S:${t.earnedSilver} B:${t.earnedBronze}',
                          style: const TextStyle(
                            fontSize: 11,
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
                              PsColors.ciOrange,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: 'Download to Console',
                    onPressed: () => _openRemoteDownload(context, t.titleName),
                    style: IconButton.styleFrom(
                      backgroundColor: PsColors.ciGreen.withValues(alpha: 0.18),
                      foregroundColor: PsColors.ciGreenBright,
                    ),
                    icon: const Icon(Icons.download_rounded, size: 20),
                  ),
                ],
              ),
            ),
          )
        else if (filteredLocal.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: PsColors.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: PsColors.border),
            ),
            child: Column(
              children: [
                const Text(
                  'No games saved here yet.',
                  style: TextStyle(fontSize: 13.5, color: PsColors.textMuted),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: widget.onOpenStore,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                  ),
                  child: const Text(
                    'Browse PS Store CI',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          )
        else
          ...filteredLocal.map(
            (g) => GestureDetector(
              onTap: () => _openEditModal(context, g),
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: PsColors.card,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: PsColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(13),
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
                          Text(
                            '${g.status.toUpperCase()} · ${g.hoursPlayed}h · ${g.trophiesEarned}/${g.trophiesTotal} Trophies',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: PsColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Download to Console',
                      onPressed: () => _openRemoteDownload(context, g.title),
                      style: IconButton.styleFrom(
                        backgroundColor: PsColors.ciGreen.withValues(alpha: 0.18),
                        foregroundColor: PsColors.ciGreenBright,
                      ),
                      icon: const Icon(Icons.download_rounded, size: 19),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _fallback() => Container(
        width: 56,
        height: 56,
        color: PsColors.surface,
        child: const Icon(Icons.sports_esports_rounded, color: PsColors.ciOrange),
      );

  Widget _chip(String id, String label) {
    final selected = _filter == id;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _filter = id),
      selectedColor: Colors.white,
      backgroundColor: PsColors.card,
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w800,
        color: selected ? Colors.black : PsColors.textMuted,
      ),
      side: const BorderSide(color: PsColors.border),
    );
  }

  void _openEditModal(BuildContext context, LocalLibraryGame g) {
    String status = g.status;
    final hoursCtrl = TextEditingController(text: '${g.hoursPlayed}');
    final earnedCtrl = TextEditingController(text: '${g.trophiesEarned}');
    bool plat = g.platinum;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: PsColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                g.title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: status,
                dropdownColor: PsColors.surface,
                decoration: const InputDecoration(labelText: 'Status'),
                items: const [
                  DropdownMenuItem(value: 'playing', child: Text('Playing')),
                  DropdownMenuItem(value: 'owned', child: Text('Owned')),
                  DropdownMenuItem(value: 'completed', child: Text('Completed')),
                  DropdownMenuItem(value: 'wishlist', child: Text('Wishlist')),
                ],
                onChanged: (v) {
                  if (v != null) setModalState(() => status = v);
                },
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: hoursCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Hours'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: earnedCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Trophies (/${g.trophiesTotal})',
                      ),
                    ),
                  ),
                ],
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Platinum Unlocked',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                value: plat,
                activeThumbColor: PsColors.ciOrange,
                onChanged: (v) => setModalState(() => plat = v),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  OutlinedButton(
                    onPressed: () {
                      widget.state.deleteLibraryEntry(g.id);
                      Navigator.pop(ctx);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.redAccent,
                      side: BorderSide(
                        color: Colors.redAccent.withValues(alpha: 0.4),
                      ),
                    ),
                    child: const Text('Remove'),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        widget.state.saveLibraryEntry(
                          LocalLibraryGame(
                            id: g.id,
                            title: g.title,
                            platform: g.platform,
                            status: status,
                            hoursPlayed:
                                int.tryParse(hoursCtrl.text) ?? g.hoursPlayed,
                            trophiesEarned: (int.tryParse(earnedCtrl.text) ??
                                    g.trophiesEarned)
                                .clamp(
                                  0,
                                  g.trophiesTotal > 0 ? g.trophiesTotal : 500,
                                ),
                            trophiesTotal: g.trophiesTotal,
                            platinum: plat,
                            rating: g.rating,
                            accentFrom: g.accentFrom,
                            accentTo: g.accentTo,
                            updatedAt: DateTime.now().toIso8601String(),
                          ),
                        );
                        Navigator.pop(ctx);
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: PsColors.ciOrange,
                        foregroundColor: Colors.black,
                      ),
                      child: const Text(
                        'Save Progress',
                        style: TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
