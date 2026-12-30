import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'data/ci_seed_data.dart';
import 'l10n/app_localizations.dart';
import 'models/ps_models.dart';
import 'screens/console_control_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/library_screen.dart';
import 'screens/play_screen.dart';
import 'screens/search_screen.dart';
import 'screens/social_screen.dart';
import 'screens/store_screen.dart';
import 'services/app_state.dart';
import 'theme/ps_theme.dart';
import 'widgets/ps_widgets.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const IvoryPlayCiApp());
}

class IvoryPlayCiApp extends StatefulWidget {
  const IvoryPlayCiApp({super.key});

  @override
  State<IvoryPlayCiApp> createState() => _IvoryPlayCiAppState();
}

class _IvoryPlayCiAppState extends State<IvoryPlayCiApp> {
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
    final region = _state.storeRegion == 'US' ? 'en-us' : 'fr-fr';
    final query = Uri.encodeComponent(item.title);
    final uri = Uri.parse('https://store.playstation.com/$region/search/$query');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _state,
      builder: (context, _) {
        return MaterialApp(
          title: 'IvoryPlay CI',
          debugShowCheckedModeBanner: false,
          theme: buildPsTheme(),
          locale: _state.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Builder(
            builder: (ctx) {
              final l10n = AppLocalizations.of(ctx)!;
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
                              Expanded(
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(99),
                                  onTap: () => _openProfileSheet(ctx, l10n),
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(2),
                                        decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient:
                                              PsColors.ciLightbarGradient,
                                        ),
                                        child: const CircleAvatar(
                                          radius: 19,
                                          backgroundColor: PsColors.card,
                                          backgroundImage: AssetImage(
                                            'assets/ivoryplay_icon.png',
                                          ),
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
                                              _state.gamerTag,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w900,
                                                color: Colors.white,
                                              ),
                                            ),
                                            Text(
                                              '${l10n.appTitle} · ${_state.city}',
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: PsColors.textMuted,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              // 1-Tap FR / EN Language Switcher (Point 11)
                              InkWell(
                                borderRadius: BorderRadius.circular(99),
                                onTap: () {
                                  final next =
                                      _state.locale.languageCode == 'fr'
                                          ? 'en'
                                          : 'fr';
                                  _state.setLocale(next);
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: PsColors.card,
                                    borderRadius: BorderRadius.circular(99),
                                    border: Border.all(color: PsColors.border),
                                  ),
                                  child: Text(
                                    _state.locale.languageCode.toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w900,
                                      color: PsColors.ciOrange,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 7),
                              PsCircleIconBtn(
                                icon: Icons.gamepad_rounded,
                                tooltip: l10n.consoleControlHub,
                                onPressed: () => Navigator.of(ctx).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        ConsoleControlScreen(state: _state),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 7),
                              PsCircleIconBtn(
                                icon: Icons.groups_outlined,
                                tooltip: l10n.squadsTitle,
                                onPressed: () => Navigator.of(ctx).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        SocialScreen(state: _state),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 7),
                              PsCircleIconBtn(
                                icon: Icons.info_outline_rounded,
                                tooltip: l10n.aboutTitle,
                                onPressed: () => _openAboutSheet(ctx, l10n),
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
                        child: CircularProgressIndicator(
                          color: PsColors.ciOrange,
                        ),
                      )
                    : IndexedStack(
                        index: _tabIndex,
                        children: [
                          PlayScreen(
                            state: _state,
                            onSwitchTab: (i) => setState(() => _tabIndex = i),
                            onOpenStoreItem: (item) =>
                                _openStoreItemSheet(ctx, item, l10n),
                            onEditProfile: () => _openProfileSheet(ctx, l10n),
                          ),
                          ExploreScreen(state: _state),
                          StoreScreen(
                            state: _state,
                            onOpenItem: (item) =>
                                _openStoreItemSheet(ctx, item, l10n),
                          ),
                          LibraryScreen(
                            state: _state,
                            onOpenStore: () => setState(() => _tabIndex = 2),
                          ),
                          SearchScreen(
                            state: _state,
                            onOpenStoreItem: (item) =>
                                _openStoreItemSheet(ctx, item, l10n),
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
                      indicatorColor:
                          PsColors.ciOrange.withValues(alpha: 0.22),
                      onDestinationSelected: (i) =>
                          setState(() => _tabIndex = i),
                      destinations: [
                        NavigationDestination(
                          icon: const Icon(Icons.sports_esports_outlined),
                          selectedIcon: const Icon(
                            Icons.sports_esports_rounded,
                            color: PsColors.ciOrange,
                          ),
                          label: l10n.tabHome,
                        ),
                        NavigationDestination(
                          icon: const Icon(Icons.menu_book_outlined),
                          selectedIcon: const Icon(
                            Icons.menu_book_rounded,
                            color: PsColors.ciOrange,
                          ),
                          label: l10n.tabGuides,
                        ),
                        NavigationDestination(
                          icon: const Icon(Icons.shopping_bag_outlined),
                          selectedIcon: const Icon(
                            Icons.shopping_bag_rounded,
                            color: PsColors.ciOrange,
                          ),
                          label: l10n.tabStore,
                        ),
                        NavigationDestination(
                          icon: const Icon(Icons.grid_view_outlined),
                          selectedIcon: const Icon(
                            Icons.grid_view_rounded,
                            color: PsColors.ciOrange,
                          ),
                          label: l10n.tabLibrary,
                        ),
                        NavigationDestination(
                          icon: const Icon(Icons.search_outlined),
                          selectedIcon: const Icon(
                            Icons.search_rounded,
                            color: PsColors.ciOrange,
                          ),
                          label: l10n.tabSearch,
                        ),
                      ],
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

  void _openAboutSheet(BuildContext context, AppLocalizations l10n) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: PsColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    'assets/ivoryplay_icon.png',
                    width: 44,
                    height: 44,
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${l10n.appTitle} v2.0.1',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      l10n.unofficialTag,
                      style: const TextStyle(
                        fontSize: 12,
                        color: PsColors.ciOrangeSoft,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              l10n.unofficialDisclaimer,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFFCBD5E1),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: PsColors.ciGreen.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: PsColors.ciGreen.withValues(alpha: 0.35),
                ),
              ),
              child: Text(
                l10n.securityNote,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFFD1FAE5),
                  height: 1.45,
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(ctx),
                style: FilledButton.styleFrom(
                  backgroundColor: PsColors.ciOrange,
                  foregroundColor: Colors.black,
                ),
                child: Text(
                  l10n.done,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openProfileSheet(BuildContext context, AppLocalizations l10n) {
    final tagCtrl = TextEditingController(text: _state.gamerTag);
    final lvlCtrl = TextEditingController(text: '${_state.trophyLevel}');
    final platCtrl = TextEditingController(text: '${_state.platinumCount}');
    final goldCtrl = TextEditingController(text: '${_state.goldCount}');
    final silvCtrl = TextEditingController(text: '${_state.silverCount}');
    final brnzCtrl = TextEditingController(text: '${_state.bronzeCount}');
    String consoleModel = _state.consoleModel;
    String region = _state.storeRegion;
    String city = _state.city;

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
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.editProfile,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: tagCtrl,
                  decoration: InputDecoration(labelText: l10n.gamerTag),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: consoleModel,
                        dropdownColor: PsColors.surface,
                        decoration:
                            InputDecoration(labelText: l10n.consoleModel),
                        items: const [
                          DropdownMenuItem(value: 'PS5 Pro', child: Text('PS5 Pro')),
                          DropdownMenuItem(value: 'PS5', child: Text('PS5')),
                          DropdownMenuItem(value: 'PS4 Pro', child: Text('PS4 Pro')),
                          DropdownMenuItem(value: 'PS4', child: Text('PS4')),
                        ],
                        onChanged: (v) {
                          if (v != null) setModalState(() => consoleModel = v);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: region,
                        dropdownColor: PsColors.surface,
                        decoration:
                            InputDecoration(labelText: l10n.storeRegion),
                        items: const [
                          DropdownMenuItem(value: 'FR', child: Text('FR (€)')),
                          DropdownMenuItem(value: 'US', child: Text('US (\$)')),
                        ],
                        onChanged: (v) {
                          if (v != null) setModalState(() => region = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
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
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: lvlCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'LVL'),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: TextField(
                        controller: platCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Plat'),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: TextField(
                        controller: goldCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Gold'),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: TextField(
                        controller: silvCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Silv'),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: TextField(
                        controller: brnzCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Brnz'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      _state.updateProfile(
                        gamerTag: tagCtrl.text,
                        consoleModel: consoleModel,
                        storeRegion: region,
                        city: city,
                        trophyLevel:
                            int.tryParse(lvlCtrl.text) ?? _state.trophyLevel,
                        platinumCount: int.tryParse(platCtrl.text) ??
                            _state.platinumCount,
                        goldCount:
                            int.tryParse(goldCtrl.text) ?? _state.goldCount,
                        silverCount:
                            int.tryParse(silvCtrl.text) ?? _state.silverCount,
                        bronzeCount:
                            int.tryParse(brnzCtrl.text) ?? _state.bronzeCount,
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
      ),
    );
  }

  void _openStoreItemSheet(
    BuildContext context,
    StoreItem item,
    AppLocalizations l10n,
  ) {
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
                height: 150,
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
                    Text(
                      l10n.lastUpdated(_state.catalogLastUpdated),
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: PsColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _state.formatStorePrice(item),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    if (item.priceXof > 0) ...[
                      const SizedBox(height: 6),
                      Text(
                        'FR: €${item.finalEur.toStringAsFixed(2)}   ·   US: \$${item.finalUsd.toStringAsFixed(2)}',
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
                    l10n.openOfficialStore(_state.storeRegion),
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
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                      ),
                      child: Text(
                        l10n.statusPlaying,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        _state.upsertLibraryFromStore(item, 'owned');
                        Navigator.pop(ctx);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: PsColors.border),
                      ),
                      child: Text(l10n.statusOwned),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        _state.upsertLibraryFromStore(item, 'wishlist');
                        Navigator.pop(ctx);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: PsColors.ciOrange,
                        side: BorderSide(
                          color: PsColors.ciOrange.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Text(l10n.statusWishlist),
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
