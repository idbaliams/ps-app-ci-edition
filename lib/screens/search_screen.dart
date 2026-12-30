import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../l10n/app_localizations.dart';
import '../models/ps_models.dart';
import '../services/app_state.dart';
import '../theme/ps_theme.dart';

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

  Future<void> _searchOfficialStore(String q) async {
    final region = widget.state.storeRegion == 'US' ? 'en-us' : 'fr-fr';
    final encoded = Uri.encodeComponent(q.trim());
    final url = encoded.isEmpty
        ? 'https://store.playstation.com/$region/'
        : 'https://store.playstation.com/$region/search/$encoded';
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final l10n = AppLocalizations.of(context)!;
    final q = _query.trim().toLowerCase();

    final matched = q.isEmpty
        ? s.catalogItems.take(8).toList()
        : s.catalogItems
            .where(
              (g) =>
                  g.title.toLowerCase().contains(q) ||
                  g.genre.toLowerCase().contains(q) ||
                  g.publisher.toLowerCase().contains(q),
            )
            .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Text(
          l10n.tabSearch,
          style: const TextStyle(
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
            hintText: l10n.searchHint,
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
          onPressed: () => _searchOfficialStore(_query),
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
            l10n.openOfficialStore(s.storeRegion),
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 16),
        ...matched.map(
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
    );
  }
}
