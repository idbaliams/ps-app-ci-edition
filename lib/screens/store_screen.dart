import 'package:flutter/material.dart';
import '../data/ci_seed_data.dart';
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
    final items = kStoreCatalog.where((item) {
      if (_category != 'all' && item.category != _category) return false;
      if (_query.trim().isNotEmpty) {
        final q = _query.trim().toLowerCase();
        return item.title.toLowerCase().contains(q) ||
            item.genre.toLowerCase().contains(q) ||
            item.publisher.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PS Store · CI Edition',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Compare FR & US prices in FCFA (XOF)',
                    style: TextStyle(fontSize: 12, color: PsColors.textMuted),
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
        const SizedBox(height: 12),
        TextField(
          onChanged: (v) => setState(() => _query = v),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search_rounded, size: 20),
            hintText: 'Search PS5/PS4 games, PS Plus, PSN cards...',
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _catChip('all', 'All'),
              const SizedBox(width: 8),
              _catChip('game', 'PS5 & PS4 Games'),
              const SizedBox(width: 8),
              _catChip('psplus', 'PS Plus'),
              const SizedBox(width: 8),
              _catChip('card', 'PSN Gift Cards'),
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
            final inLib = s.localLibrary.any((e) => e.id == item.id);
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
                      height: 112,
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
                                ? PsColors.online.withValues(alpha: 0.18)
                                : PsColors.psBlue,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            inLib ? 'Saved' : 'View',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: inLib ? PsColors.online : Colors.white,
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
    );
  }

  Widget _currBtn(String code, String label, AppState s) {
    final active = s.currency == code;
    return GestureDetector(
      onTap: () => s.setCurrency(code),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
          color: active ? PsColors.psBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            color: active ? Colors.white : PsColors.textMuted,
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
