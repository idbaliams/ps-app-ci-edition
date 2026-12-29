import 'package:flutter/material.dart';
import '../data/ci_seed_data.dart';
import '../models/ps_models.dart';
import '../services/app_state.dart';
import '../theme/ps_theme.dart';
import 'psn_link_screen.dart';

class SocialScreen extends StatefulWidget {
  final AppState state;
  final int initialTab;
  const SocialScreen({
    super.key,
    required this.state,
    this.initialTab = 0,
  });

  @override
  State<SocialScreen> createState() => _SocialScreenState();
}

class _SocialScreenState extends State<SocialScreen> {
  late int _subTab;

  @override
  void initState() {
    super.initState();
    _subTab = widget.initialTab;
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _subTab == 0 ? 'Friends' : 'Parties & Messages',
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
        ),
      ),
      body: AnimatedBuilder(
        animation: s,
        builder: (context, _) => ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        Row(
          children: [
            Expanded(
              child: SegmentedButton<int>(
                segments: [
                  ButtonSegment(
                    value: 0,
                    label: Text('PSN Friends (${s.psnFriends.length})'),
                  ),
                  ButtonSegment(
                    value: 1,
                    label: Text('CI Parties (${s.parties.length})'),
                  ),
                ],
                selected: {_subTab},
                onSelectionChanged: (v) => setState(() => _subTab = v.first),
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith(
                    (states) => states.contains(WidgetState.selected)
                        ? PsColors.psBlue
                        : PsColors.card,
                  ),
                  foregroundColor: WidgetStateProperty.all(Colors.white),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        if (_subTab == 0) ...[
          if (!s.isPsnLinked)
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: PsColors.card,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: PsColors.border),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.people_alt_rounded,
                    size: 42,
                    color: PsColors.psElectric,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'See Your Real PSN Friends Online',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Link your PlayStation Network account via NPSSO to view live online status, avatars, and what games your friends are playing right now.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12.5, color: PsColors.textMuted),
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => PsnLinkScreen(state: s),
                      ),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: PsColors.psBlue,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.link_rounded, size: 18),
                    label: const Text('Link PSN via NPSSO'),
                  ),
                ],
              ),
            )
          else if (s.psnFriends.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: PsColors.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: PsColors.border),
              ),
              child: const Text(
                'No PSN friends returned yet. Tap Sync in PSN & Console Link to refresh.',
                textAlign: TextAlign.center,
                style: TextStyle(color: PsColors.textMuted),
              ),
            )
          else
            ...s.psnFriends.map(
              (f) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: PsColors.card,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: PsColors.border),
                ),
                child: Row(
                  children: [
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: PsColors.psDeep,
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
                            width: 11,
                            height: 11,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: f.isOnline
                                  ? PsColors.online
                                  : Colors.blueGrey,
                              border: Border.all(
                                color: PsColors.card,
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                      ],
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
                                  f.onlineId,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              if (f.isPlus) ...[
                                const SizedBox(width: 6),
                                const Icon(
                                  Icons.add_box_rounded,
                                  size: 14,
                                  color: PsColors.gold,
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            f.currentGame.isNotEmpty
                                ? 'Playing ${f.currentGame}'
                                : (f.isOnline ? 'Online' : 'Offline'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: f.isOnline
                                  ? PsColors.psElectric
                                  : PsColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (f.platform.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white10,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          f.platform,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ] else ...[
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Côte d’Ivoire Squad Parties',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
              ),
              FilledButton.icon(
                onPressed: () => _openCreatePartySheet(context),
                style: FilledButton.styleFrom(
                  backgroundColor: PsColors.psBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                ),
                icon: const Icon(Icons.add_rounded, size: 17),
                label: const Text(
                  'New Party',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...s.parties.map((p) {
            final joined = p.members.contains(s.activeOnlineId);
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: PsColors.card,
                borderRadius: BorderRadius.circular(20),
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
                          color: PsColors.psBlue,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          p.platform,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        p.city,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: PsColors.textMuted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${p.members.length}/${p.maxPlayers} players',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: PsColors.psElectric,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    p.title,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '${p.gameTitle} · Host: ${p.hostPsnId}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: PsColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _openPartyChat(context, p),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: PsColors.border),
                          ),
                          icon: const Icon(Icons.chat_bubble_outline_rounded, size: 16),
                          label: const Text('Party Chat'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton(
                          onPressed: () => s.toggleJoinParty(p.id),
                          style: FilledButton.styleFrom(
                            backgroundColor: joined
                                ? PsColors.online.withValues(alpha: 0.2)
                                : PsColors.psBlue,
                            foregroundColor:
                                joined ? PsColors.online : Colors.white,
                          ),
                          child: Text(joined ? 'Joined ✓' : 'Join Party'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ],
    ),
      ),
    );
  }

  void _openCreatePartySheet(BuildContext context) {
    final titleCtrl = TextEditingController();
    final gameCtrl = TextEditingController(text: 'EA SPORTS FC™ 26');
    String platform = 'PS5';
    String city = widget.state.localCity;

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
              const Text(
                'Start a Côte d’Ivoire Party',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Party Title',
                  hintText: 'e.g. Cocody Pro Clubs Night',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: gameCtrl,
                decoration: const InputDecoration(labelText: 'Game'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: platform,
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
                      value: kCiCities.contains(city) ? city : 'Abidjan',
                      dropdownColor: PsColors.surface,
                      decoration: const InputDecoration(labelText: 'City'),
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
                    if (titleCtrl.text.trim().length < 2) return;
                    widget.state.createParty(
                      title: titleCtrl.text,
                      gameTitle: gameCtrl.text,
                      platform: platform,
                      city: city,
                      maxPlayers: 4,
                      micRequired: true,
                    );
                    Navigator.pop(ctx);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: PsColors.psBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                  child: const Text('Launch Party'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openPartyChat(BuildContext context, CiParty party) {
    final msgCtrl = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: PsColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => AnimatedBuilder(
        animation: widget.state,
        builder: (ctx, _) {
          final msgs = widget.state.partyChats[party.id] ?? const [];
          return Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              16,
              16,
              MediaQuery.of(ctx).viewInsets.bottom + 16,
            ),
            child: SizedBox(
              height: MediaQuery.of(ctx).size.height * 0.62,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    party.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    '${party.gameTitle} · ${party.members.join(', ')}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: PsColors.psElectric,
                    ),
                  ),
                  const Divider(height: 20, color: PsColors.border),
                  Expanded(
                    child: msgs.isEmpty
                        ? const Center(
                            child: Text(
                              'Share your PSN ID or lobby invite code here!',
                              style: TextStyle(color: PsColors.textMuted),
                            ),
                          )
                        : ListView.builder(
                            itemCount: msgs.length,
                            itemBuilder: (_, idx) {
                              final m = msgs[idx];
                              return Align(
                                alignment: m.isMine
                                    ? Alignment.centerRight
                                    : Alignment.centerLeft,
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 13,
                                    vertical: 9,
                                  ),
                                  decoration: BoxDecoration(
                                    color: m.isMine
                                        ? PsColors.psBlue
                                        : PsColors.card,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${m.sender} · ${m.timeLabel}',
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: Colors.white70,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        m.text,
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: msgCtrl,
                          decoration: const InputDecoration(
                            hintText: 'Message squad...',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        onPressed: () {
                          if (msgCtrl.text.trim().isEmpty) return;
                          widget.state.sendPartyMessage(party.id, msgCtrl.text);
                          msgCtrl.clear();
                        },
                        style: IconButton.styleFrom(
                          backgroundColor: PsColors.psBlue,
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.send_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
