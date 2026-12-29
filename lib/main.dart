import 'package:flutter/material.dart';
import 'models/ps_models.dart';
import 'screens/explore_screen.dart';
import 'screens/library_screen.dart';
import 'screens/play_screen.dart';
import 'screens/psn_link_screen.dart';
import 'screens/social_screen.dart';
import 'screens/store_screen.dart';
import 'services/app_state.dart';
import 'theme/ps_theme.dart';
import 'widgets/ps_widgets.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PsAppCiEdition());
}

class PsAppCiEdition extends StatefulWidget {
  const PsAppCiEdition({super.key});

  @override
  State<PsAppCiEdition> createState() => _PsAppCiEditionState();
}

class _PsAppCiEditionState extends State<PsAppCiEdition> {
  final AppState _state = AppState();
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    _state.init();
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PS App CI Edition',
      debugShowCheckedModeBanner: false,
      theme: buildPsTheme(),
      home: AnimatedBuilder(
        animation: _state,
        builder: (context, _) {
          return Scaffold(
            appBar: AppBar(
              titleSpacing: 14,
              title: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(11),
                      gradient: const LinearGradient(
                        colors: [PsColors.psBlue, PsColors.psDeep],
                      ),
                    ),
                    child: const Icon(
                      Icons.sports_esports_rounded,
                      size: 19,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'PS App CI Edition',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        _state.isPsnLinked
                            ? 'PSN: ${_state.activeOnlineId}'
                            : 'Tap Link icon for PSN & PS5/PS4',
                        style: TextStyle(
                          fontSize: 10.5,
                          color: _state.isPsnLinked
                              ? PsColors.online
                              : PsColors.textMuted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                IconButton(
                  tooltip: 'Link PSN & Scan PS4/PS5',
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => PsnLinkScreen(state: _state),
                      ),
                    );
                  },
                  icon: Badge(
                    isLabelVisible: !_state.isPsnLinked,
                    backgroundColor: PsColors.psElectric,
                    smallSize: 8,
                    child: const Icon(Icons.link_rounded),
                  ),
                ),
                const SizedBox(width: 4),
              ],
            ),
            body: !_state.initialized
                ? const Center(
                    child: CircularProgressIndicator(color: PsColors.psElectric),
                  )
                : IndexedStack(
                    index: _tabIndex,
                    children: [
                      PlayScreen(
                        state: _state,
                        onSwitchTab: (i) => setState(() => _tabIndex = i),
                        onOpenStoreItem: (item) =>
                            _openStoreItemSheet(context, item),
                      ),
                      const ExploreScreen(),
                      StoreScreen(
                        state: _state,
                        onOpenItem: (item) =>
                            _openStoreItemSheet(context, item),
                      ),
                      LibraryScreen(
                        state: _state,
                        onOpenStore: () => setState(() => _tabIndex = 2),
                      ),
                      SocialScreen(state: _state),
                    ],
                  ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _tabIndex,
              backgroundColor: PsColors.surface,
              indicatorColor: PsColors.psBlue.withValues(alpha: 0.25),
              onDestinationSelected: (i) => setState(() => _tabIndex = i),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.sports_esports_outlined),
                  selectedIcon: Icon(
                    Icons.sports_esports_rounded,
                    color: PsColors.psElectric,
                  ),
                  label: 'Play',
                ),
                NavigationDestination(
                  icon: Icon(Icons.explore_outlined),
                  selectedIcon: Icon(
                    Icons.explore_rounded,
                    color: PsColors.psElectric,
                  ),
                  label: 'Explore',
                ),
                NavigationDestination(
                  icon: Icon(Icons.shopping_bag_outlined),
                  selectedIcon: Icon(
                    Icons.shopping_bag_rounded,
                    color: PsColors.psElectric,
                  ),
                  label: 'PS Store',
                ),
                NavigationDestination(
                  icon: Icon(Icons.grid_view_outlined),
                  selectedIcon: Icon(
                    Icons.grid_view_rounded,
                    color: PsColors.psElectric,
                  ),
                  label: 'Library',
                ),
                NavigationDestination(
                  icon: Icon(Icons.people_outline_rounded),
                  selectedIcon: Icon(
                    Icons.people_rounded,
                    color: PsColors.psElectric,
                  ),
                  label: 'Social',
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openStoreItemSheet(BuildContext context, StoreItem item) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: PsColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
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
                height: 155,
              ),
              const SizedBox(height: 14),
              Text(
                item.title,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                '${item.publisher} · ${item.genre} · ${item.releaseYear}',
                style: const TextStyle(fontSize: 12, color: PsColors.textMuted),
              ),
              const SizedBox(height: 10),
              Text(
                item.description,
                style: const TextStyle(
                  fontSize: 13.5,
                  color: Color(0xFFCBD5E1),
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: PsColors.bg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: PsColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'CÔTE D’IVOIRE ESTIMATED PRICE',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: PsColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatFcfa(item.finalXof),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    if (item.priceXof > 0) ...[
                      const SizedBox(height: 6),
                      Text(
                        'France Store: €${item.finalEur.toStringAsFixed(2)}   ·   USA Store: \$${item.finalUsd.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: PsColors.psElectric,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        _state.upsertLibraryFromStore(item, 'playing');
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Set ${item.title} as Playing'),
                          ),
                        );
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: PsColors.psBlue,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Playing'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        _state.upsertLibraryFromStore(item, 'owned');
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Added ${item.title} to Library'),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: PsColors.border),
                      ),
                      child: const Text('Library'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        _state.upsertLibraryFromStore(item, 'wishlist');
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Saved ${item.title} to Wishlist'),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFF472B6),
                        side: const BorderSide(color: Color(0x55F472B6)),
                      ),
                      child: const Text('Wishlist'),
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
