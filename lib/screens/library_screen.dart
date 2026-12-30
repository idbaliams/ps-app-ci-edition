import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../l10n/app_localizations.dart';
import '../models/ps_models.dart';
import '../services/app_state.dart';
import '../theme/ps_theme.dart';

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
  String _filter = 'all';

  Future<void> _openRemoteDownload() async {
    await launchUrl(
      Uri.parse('https://library.playstation.com'),
      mode: LaunchMode.externalApplication,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final l10n = AppLocalizations.of(context)!;

    final filtered = _filter == 'all'
        ? s.library
        : s.library.where((g) => g.status == _filter).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Text(
          l10n.libraryTitle,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 10),

        // Official Remote Download Banner
        InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: _openRemoteDownload,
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
            child: Row(
              children: [
                const Icon(
                  Icons.download_for_offline_rounded,
                  color: PsColors.ciGreenBright,
                  size: 26,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.downloadToConsole,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        l10n.officialWebLibrary,
                        style: const TextStyle(
                          fontSize: 11,
                          color: PsColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.open_in_new_rounded,
                    size: 18, color: PsColors.ciGreenBright),
              ],
            ),
          ),
        ),

        const SizedBox(height: 12),

        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _chip('all', '${l10n.catAll} (${s.library.length})'),
              const SizedBox(width: 8),
              _chip('playing', l10n.statusPlaying),
              const SizedBox(width: 8),
              _chip('owned', l10n.statusOwned),
              const SizedBox(width: 8),
              _chip('completed', l10n.statusCompleted),
              const SizedBox(width: 8),
              _chip('wishlist', l10n.statusWishlist),
            ],
          ),
        ),
        const SizedBox(height: 14),

        if (filtered.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: PsColors.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: PsColors.border),
            ),
            child: Column(
              children: [
                Text(
                  l10n.libraryEmpty,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    color: PsColors.textMuted,
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: widget.onOpenStore,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                  ),
                  child: Text(
                    l10n.browsePrices,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          )
        else
          ...filtered.map(
            (g) => GestureDetector(
              onTap: () => _openEditModal(context, g, l10n),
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
                            '${g.hoursPlayed}h · ${g.trophiesEarned}/${g.trophiesTotal} (${g.progressPercent}%)',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: PsColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.downloadToConsole,
                      onPressed: _openRemoteDownload,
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

  void _openEditModal(
    BuildContext context,
    LocalLibraryGame g,
    AppLocalizations l10n,
  ) {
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
                items: [
                  DropdownMenuItem(value: 'playing', child: Text(l10n.statusPlaying)),
                  DropdownMenuItem(value: 'owned', child: Text(l10n.statusOwned)),
                  DropdownMenuItem(
                    value: 'completed',
                    child: Text(l10n.statusCompleted),
                  ),
                  DropdownMenuItem(value: 'wishlist', child: Text(l10n.statusWishlist)),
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
                  'Platinum',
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
                    ),
                    child: const Icon(Icons.delete_outline_rounded),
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
                      child: Text(
                        l10n.save,
                        style: const TextStyle(fontWeight: FontWeight.w900),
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
