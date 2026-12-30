import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/ci_seed_data.dart';
import '../l10n/app_localizations.dart';
import '../services/app_state.dart';
import '../theme/ps_theme.dart';
import '../widgets/ps_widgets.dart';

/// Clean local Squad Planner (zero fake players or fake tournaments).
/// Users create their own session invites and copy them to WhatsApp/PSN.
class SocialScreen extends StatelessWidget {
  final AppState state;
  const SocialScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              l10n.squadsTitle,
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
            ),
            actions: [
              TextButton.icon(
                onPressed: () => _openCreateSheet(context, l10n),
                icon: const Icon(Icons.add_rounded, color: PsColors.ciOrange),
                label: Text(
                  l10n.newSquad,
                  style: const TextStyle(
                    color: PsColors.ciOrange,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
            bottom: const PreferredSize(
              preferredSize: Size.fromHeight(2),
              child: CiLightbar(height: 2),
            ),
          ),
          body: state.squads.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.groups_rounded,
                          size: 48,
                          color: PsColors.ciOrange,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.squadsEmpty,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: PsColors.textMuted,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: () => _openCreateSheet(context, l10n),
                          style: FilledButton.styleFrom(
                            backgroundColor: PsColors.ciOrange,
                            foregroundColor: Colors.black,
                          ),
                          icon: const Icon(Icons.add_rounded),
                          label: Text(
                            l10n.newSquad,
                            style: const TextStyle(fontWeight: FontWeight.w900),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                  itemCount: state.squads.length,
                  itemBuilder: (_, idx) {
                    final sq = state.squads[idx];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: PsColors.card,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: PsColors.border),
                      ),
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
                                  color: PsColors.ciOrange,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  sq.platform,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${sq.city}${sq.schedule.isNotEmpty ? ' · ${sq.schedule}' : ''}',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: PsColors.textMuted,
                                ),
                              ),
                              const Spacer(),
                              IconButton(
                                icon: const Icon(
                                  Icons.copy_rounded,
                                  size: 18,
                                  color: PsColors.ciGreenBright,
                                ),
                                onPressed: () async {
                                  final invite =
                                      '${sq.title} — ${sq.gameTitle} (${sq.platform}, ${sq.city}) · Host: ${state.gamerTag} ${sq.schedule}';
                                  await Clipboard.setData(
                                    ClipboardData(text: invite),
                                  );
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(l10n.copiedMsg)),
                                    );
                                  }
                                },
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  size: 18,
                                  color: Colors.redAccent,
                                ),
                                onPressed: () => state.deleteSquadNote(sq.id),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            sq.title,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            sq.gameTitle,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: PsColors.ciOrangeSoft,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        );
      },
    );
  }

  void _openCreateSheet(BuildContext context, AppLocalizations l10n) {
    final titleCtrl = TextEditingController();
    final gameCtrl = TextEditingController(text: 'EA SPORTS FC™ 26');
    final timeCtrl = TextEditingController(text: '20:00 GMT');
    String platform = 'PS5';
    String city = state.city;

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
                l10n.newSquad,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Session Title'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: gameCtrl,
                decoration: const InputDecoration(labelText: 'Game'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: timeCtrl,
                decoration: const InputDecoration(labelText: 'Kickoff / Time'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: platform,
                      dropdownColor: PsColors.surface,
                      decoration: const InputDecoration(labelText: 'Platform'),
                      items: const [
                        DropdownMenuItem(value: 'PS5', child: Text('PS5')),
                        DropdownMenuItem(value: 'PS4', child: Text('PS4')),
                        DropdownMenuItem(
                          value: 'PS4 / PS5',
                          child: Text('PS4 / PS5'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setModalState(() => platform = v);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: kCiCities.contains(city) ? city : 'Abidjan',
                      dropdownColor: PsColors.surface,
                      decoration: InputDecoration(labelText: l10n.cityCi),
                      items: kCiCities
                          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setModalState(() => city = v);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    if (titleCtrl.text.trim().isEmpty) return;
                    state.addSquadNote(
                      title: titleCtrl.text,
                      gameTitle: gameCtrl.text,
                      platform: platform,
                      city: city,
                      schedule: timeCtrl.text,
                    );
                    Navigator.pop(ctx);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: PsColors.ciOrange,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                  child: Text(
                    l10n.save,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
