import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'models/ps_models.dart';
import 'screens/console_control_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/library_screen.dart';
import 'screens/play_screen.dart';
import 'screens/psn_link_screen.dart';
import 'screens/search_screen.dart';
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

  Future<void> _openOfficialStoreForItem(StoreItem item) async {
    final region = _state.localStoreRegion == 'US' ? 'en-us' : 'fr-fr';
    final query = Uri.encodeComponent(item.title);
    final uri = Uri.parse('https://store.playstation.com/$region/search/$query');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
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
            appBar: PreferredSize(
              preferredSize: const Size.fromHeight(62),
              child: SafeArea(
                bottom: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 6, 14, 8),
                      child: Row(
                        children: [
                          // Official PS App Left Profile Avatar + Online ID + Trophy Level
                          Expanded(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(99),
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => PsnLinkScreen(state: _state),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(2),
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: PsColors.ciLightbarGradient,
                                    ),
                                    child: Stack(
                                      children: [
                                        CircleAvatar(
                                          radius: 19,
                                          backgroundColor: PsColors.card,
                                          backgroundImage: (_state.psnAccount
                                                      ?.avatarUrl.isNotEmpty ??
                                                  false)
                                              ? NetworkImage(
                                                  _state.psnAccount!.avatarUrl,
                                                )
                                              : const AssetImage(
                                                  'assets/ps_ci_icon.png',
                                                ) as ImageProvider,
                                        ),
                                        Positioned(
                                          right: 0,
                                          bottom: 0,
                                          child: Container(
                                            width: 10,
                                            height: 10,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: _state.isPsnLinked
                                                  ? PsColors.ciGreenBright
                                                  : PsColors.ciOrange,
                                              border: Border.all(
                                                color: PsColors.bg,
                                                width: 1.8,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          _state.activeOnlineId,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w900,
                                            color: Colors.white,
                                          ),
                                        ),
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.star_rounded,
                                              size: 12,
                                              color: PsColors.ciOrange,
                                            ),
                                            const SizedBox(width: 3),
                                            Text(
                                              'LVL ${_state.displayTrophyLevel} · PS App CI',
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: PsColors.textMuted,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // Official PS App Right Cluster: PS5 Control Hub, Friends, Messages/Parties
                          PsCircleIconBtn(
                            icon: Icons.gamepad_rounded,
                            tooltip: 'PS5 Control Hub (Wake & Remote Play)',
                            showBadge: !_state.isPsnLinked,
                            badgeColor: PsColors.ciOrange,
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    ConsoleControlScreen(state: _state),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          PsCircleIconBtn(
                            icon: Icons.people_outline_rounded,
                            tooltip: 'Friends',
                            showBadge:
                                _state.psnFriends.any((f) => f.isOnline),
                            badgeColor: PsColors.ciGreenBright,
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    SocialScreen(state: _state, initialTab: 0),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          PsCircleIconBtn(
                            icon: Icons.chat_bubble_outline_rounded,
                            tooltip: 'Parties & Messages',
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    SocialScreen(state: _state, initialTab: 1),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const CiLightbar(height: 2),
                  ],
                ),
              ),
            ),
            body: !_state.initialized
                ? const Center(
                    child: CircularProgressIndicator(color: PsColors.ciOrange),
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
                      SearchScreen(
                        state: _state,
                        onOpenStoreItem: (item) =>
                            _openStoreItemSheet(context, item),
                      ),
                    ],
                  ),
            bottomNavigationBar: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Divider(height: 1, color: PsColors.border),
                NavigationBar(
                  selectedIndex: _tabIndex,
                  height: 66,
                  backgroundColor: PsColors.surface,
                  indicatorColor: PsColors.ciOrange.withValues(alpha: 0.22),
                  onDestinationSelected: (i) => setState(() => _tabIndex = i),
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.sports_esports_outlined),
                      selectedIcon: Icon(
                        Icons.sports_esports_rounded,
                        color: PsColors.ciOrange,
                      ),
                      label: 'Play',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.rocket_launch_outlined),
                      selectedIcon: Icon(
                        Icons.rocket_launch_rounded,
                        color: PsColors.ciOrange,
                      ),
                      label: 'Explore',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.shopping_bag_outlined),
                      selectedIcon: Icon(
                        Icons.shopping_bag_rounded,
                        color: PsColors.ciOrange,
                      ),
                      label: 'PS Store',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.grid_view_outlined),
                      selectedIcon: Icon(
                        Icons.grid_view_rounded,
                        color: PsColors.ciOrange,
                      ),
                      label: 'Library',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.search_outlined),
                      selectedIcon: Icon(
                        Icons.search_rounded,
                        color: PsColors.ciOrange,
                      ),
                      label: 'Search',
                    ),
                  ],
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
                          color: PsColors.ciOrangeSoft,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => _openOfficialStoreForItem(item),
                  style: FilledButton.styleFrom(
                    backgroundColor: PsColors.ciGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                  icon: const Icon(Icons.open_in_new_rounded, size: 18),
                  label: Text(
                    'Open on Official PS Store (${_state.localStoreRegion})',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              const SizedBox(height: 10),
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
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                      ),
                      child: const Text(
                        'Playing',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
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
                        foregroundColor: PsColors.ciOrange,
                        side: BorderSide(
                          color: PsColors.ciOrange.withValues(alpha: 0.45),
                        ),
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
