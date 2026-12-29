import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/ci_seed_data.dart';
import '../models/ps_models.dart';
import '../services/app_state.dart';
import '../theme/ps_theme.dart';
import 'social_screen.dart';

/// Official PlayStation App 5th tab: Global Search across PS Store CI,
/// Synced PSN Library, Friends, CI Parties, and Official PlayStation Store web.
class SearchScreen extends StatefulWidget {
  final AppState state;
  final void Function(StoreItem item) onOpenStoreItem;

  const SearchScreen({
    super.key,
    required this.state,
    required this.onOpenStoreItem,
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _ctrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _searchOfficialPsStore(String q) async {
    final region = widget.state.localStoreRegion == 'US' ? 'en-us' : 'fr-fr';
    final encoded = Uri.encodeComponent(q.trim());
    final url = encoded.isEmpty
        ? 'https://store.playstation.com/$region/'
        : 'https://store.playstation.com/$region/search/$encoded';
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final q = _query.trim().toLowerCase();

    final matchedStore = q.isEmpty
        ? kStoreCatalog.take(6).toList()
        : kStoreCatalog
            .where(
              (g) =>
                  g.title.toLowerCase().contains(q) ||
                  g.genre.toLowerCase().contains(q) ||
                  g.publisher.toLowerCase().contains(q),
            )
            .toList();

    final matchedPsn = q.isEmpty
        ? const <PsnTrophyTitle>[]
        : s.psnTitles
            .where((t) => t.titleName.toLowerCase().contains(q))
            .toList();

    final matchedFriends = q.isEmpty
        ? const <PsnFriend>[]
        : s.psnFriends
            .where((f) => f.onlineId.toLowerCase().contains(q))
            .toList();

    final matchedParties = q.isEmpty
        ? s.parties.take(2).toList()
        : s.parties
            .where(
              (p) =>
                  p.title.toLowerCase().contains(q) ||
                  p.gameTitle.toLowerCase().contains(q) ||
                  p.city.toLowerCase().contains(q),
            )
            .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        const Text(
          'Search',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _ctrl,
          onChanged: (v) => setState(() => _query = v),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search_rounded, color: PsColors.ciOrange),
            hintText: 'Search games, PSN players, CI parties...',
            suffixIcon: _query.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18),
                    onPressed: () {
                      _ctrl.clear();
                      setState(() => _query = '');
                    },
                  )
                : null,
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => _searchOfficialPsStore(_query),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            side: BorderSide(color: PsColors.ciOrange.withValues(alpha: 0.45)),
            padding: const EdgeInsets.symmetric(vertical: 11),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          icon: const Icon(Icons.open_in_new_rounded,
              size: 17, color: PsColors.ciOrange),
          label: Text(
            q.isEmpty
                ? 'Open Official PlayStation Store (${s.localStoreRegion})'
                : 'Search "$_query" on Official PlayStation Store',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 16),

        if (matchedPsn.isNotEmpty) ...[
          _label('YOUR PSN LIBRARY'),
          ...matchedPsn.map(
            (t) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(
                backgroundColor: PsColors.card,
                child: Icon(Icons.emoji_events_rounded, color: PsColors.ciOrange),
              ),
              title: Text(
                t.titleName,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              ),
              subtitle: Text(
                '${t.platform} · ${t.progress}% Trophies',
                style: const TextStyle(fontSize: 12, color: PsColors.textMuted),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],

        if (matchedFriends.isNotEmpty) ...[
          _label('PSN FRIENDS'),
          ...matchedFriends.map(
            (f) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: PsColors.ciGreen.withValues(alpha: 0.25),
                child: Text(
                  f.onlineId.substring(0, 2).toUpperCase(),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              title: Text(
                f.onlineId,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              ),
              subtitle: Text(
                f.currentGame.isNotEmpty
                    ? 'Playing ${f.currentGame}'
                    : (f.isOnline ? 'Online' : 'Offline'),
                style: const TextStyle(fontSize: 12, color: PsColors.textMuted),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],

        if (matchedStore.isNotEmpty) ...[
          _label(q.isEmpty ? 'POPULAR ON PS STORE CI' : 'PS STORE CI RESULTS'),
          ...matchedStore.map(
            (g) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: PsColors.card,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: PsColors.border),
              ),
              child: ListTile(
                onTap: () => widget.onOpenStoreItem(g),
                leading: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    gradient: LinearGradient(
                      colors: [Color(g.accentFrom), Color(g.accentTo)],
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    g.platforms.first,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
                title: Text(
                  g.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                  ),
                ),
                subtitle: Text(
                  '${g.genre} · ${g.publisher}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: PsColors.textMuted,
                  ),
                ),
                trailing: Text(
                  s.formatStorePrice(g),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: PsColors.ciOrange,
                  ),
                ),
              ),
            ),
          ),
        ],

        if (matchedParties.isNotEmpty) ...[
          const SizedBox(height: 10),
          _label('CÔTE D’IVOIRE PARTIES'),
          ...matchedParties.map(
            (p) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: PsColors.card,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: PsColors.border),
              ),
              child: ListTile(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => SocialScreen(state: s, initialTab: 1),
                  ),
                ),
                leading: const CircleAvatar(
                  backgroundColor: Color(0x22009E60),
                  child: Icon(Icons.groups_rounded, color: PsColors.ciGreenBright),
                ),
                title: Text(
                  p.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                  ),
                ),
                subtitle: Text(
                  '${p.gameTitle} · ${p.city} (${p.members.length}/${p.maxPlayers})',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: PsColors.textMuted,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.9,
            color: PsColors.textMuted,
          ),
        ),
      );
}
