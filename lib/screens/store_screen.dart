import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/ps_models.dart';
import '../services/app_state.dart';
import '../theme/ps_theme.dart';
import '../widgets/ps_widgets.dart';

class StoreScreen extends StatefulWidget {
  final AppState state;
  final void Function(StoreItem item) onOpenItem;

  const StoreScreen({
    super.key,
    required this.state,
    required this.onOpenItem,
  });

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  String _category = 'all';
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final l10n = AppLocalizations.of(context)!;
    final items = s.catalogItems.where((item) {
      if (_category != 'all' && item.category != _category) return false;
      if (_query.trim().isNotEmpty) {
        final q = _query.trim().toLowerCase();
        return item.title.toLowerCase().contains(q) ||
            item.genre.toLowerCase().contains(q) ||
            item.publisher.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    return RefreshIndicator(
      color: PsColors.ciOrange,
      onRefresh: () => s.refreshCatalog(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.pricesTitle,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      l10n.pricesSubtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: PsColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: PsColors.card,
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: PsColors.border),
                ),
                child: Row(
                  children: [
                    _currBtn('XOF', 'FCFA', s),
                    _currBtn('EUR', '€ FR', s),
                    _currBtn('USD', '\$ US', s),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Live Catalog Last-Updated Status Row (Point 9)
          Row(
            children: [
              Icon(
                s.catalogIsLive ? Icons.cloud_done_rounded : Icons.schedule_rounded,
                size: 14,
                color: s.catalogIsLive ? PsColors.ciGreenBright : PsColors.textMuted,
              ),
              const SizedBox(width: 6),
              Text(
                l10n.lastUpdated(s.catalogLastUpdated),
                style: const TextStyle(
                  fontSize: 11.5,
                  color: PsColors.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: s.refreshingCatalog ? null : () => s.refreshCatalog(),
                style: TextButton.styleFrom(
                  foregroundColor: PsColors.ciOrange,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: s.refreshingCatalog
                    ? const SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: PsColors.ciOrange,
                        ),
                      )
                    : const Icon(Icons.refresh_rounded, size: 15),
                label: Text(
                  l10n.refreshCatalog,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),
          TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              hintText: l10n.searchHint,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _catChip('all', l10n.catAll),
                const SizedBox(width: 8),
                _catChip('game', l10n.catGames),
                const SizedBox(width: 8),
                _catChip('psplus', l10n.catSubscriptions),
                const SizedBox(width: 8),
                _catChip('card', l10n.catCards),
              ],
            ),
          ),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 10,
              childAspectRatio: 0.78,
            ),
            itemBuilder: (context, idx) {
              final item = items[idx];
              final inLib = s.library.any((e) => e.id == item.id);
              return InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => widget.onOpenItem(item),
                child: Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: PsColors.card,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: PsColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GameBoxArt(
                        title: item.title,
                        platforms: item.platforms,
                        accentFrom: item.accentFrom,
                        accentTo: item.accentTo,
                        badge: item.badge,
                        discountPercent: item.discountPercent,
                        category: item.category,
                        height: 110,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item.genre,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: PsColors.textMuted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.formatStorePrice(item),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                                if (s.currency == 'XOF' && item.priceXof > 0)
                                  Text(
                                    '€${item.finalEur.toStringAsFixed(0)} · \$${item.finalUsd.toStringAsFixed(0)}',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: PsColors.textMuted,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: inLib
                                  ? PsColors.ciGreen.withValues(alpha: 0.2)
                                  : PsColors.ciOrange,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              inLib ? '✓' : '+',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                color: inLib
                                    ? PsColors.ciGreenBright
                                    : Colors.black,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _currBtn(String code, String label, AppState s) {
    final active = s.currency == code;
    return GestureDetector(
      onTap: () => s.setCurrency(code),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
          color: active ? PsColors.ciOrange : Colors.transparent,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w900,
            color: active ? Colors.black : PsColors.textMuted,
          ),
        ),
      ),
    );
  }

  Widget _catChip(String id, String label) {
    final active = _category == id;
    return ChoiceChip(
      label: Text(label),
      selected: active,
      onSelected: (_) => setState(() => _category = id),
      selectedColor: Colors.white,
      backgroundColor: PsColors.card,
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w800,
        color: active ? Colors.black : PsColors.textMuted,
      ),
      side: const BorderSide(color: PsColors.border),
    );
  }
}
