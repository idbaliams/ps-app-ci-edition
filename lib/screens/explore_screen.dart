import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../l10n/app_localizations.dart';
import '../models/ps_models.dart';
import '../services/app_state.dart';
import '../theme/ps_theme.dart';

class ExploreScreen extends StatelessWidget {
  final AppState state;
  const ExploreScreen({super.key, required this.state});

  Future<void> _openOfficialBlog() async {
    final url = state.locale.languageCode == 'fr'
        ? 'https://blog.fr.playstation.com/'
        : 'https://blog.playstation.com/';
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final lang = state.locale.languageCode;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Text(
          l10n.guidesTitle,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.guidesSubtitle,
          style: const TextStyle(fontSize: 12.5, color: PsColors.textMuted),
        ),
        const SizedBox(height: 14),

        // Direct link to real official PlayStation Blog (no fake news!)
        InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: _openOfficialBlog,
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  PsColors.ciOrange.withValues(alpha: 0.22),
                  PsColors.card,
                ],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: PsColors.ciOrange.withValues(alpha: 0.45),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.public_rounded,
                  color: PsColors.ciOrange,
                  size: 26,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.officialPsBlog,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        l10n.officialPsBlogSub,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: PsColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.open_in_new_rounded,
                    size: 18, color: PsColors.ciOrange),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Verified Evergreen Guides loaded from live catalog.json
        ...state.guides.map(
          (g) => GestureDetector(
            onTap: () => _openGuide(context, g, lang, l10n),
            child: Container(
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: PsColors.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: PsColors.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(g.accentFrom), Color(g.accentTo)],
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.35),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                g.tag,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '${g.publishedAt} · ${g.readMinutes}m',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.white.withValues(alpha: 0.85),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          g.titleFor(lang),
                          style: const TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          g.summaryFor(lang),
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFFCBD5E1),
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${l10n.readGuide} →',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: PsColors.ciOrange,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _openGuide(
    BuildContext context,
    GuideArticle g,
    String lang,
    AppLocalizations l10n,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: PsColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        builder: (_, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  colors: [Color(g.accentFrom), Color(g.accentTo)],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    g.tag.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    g.titleFor(lang),
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              g.summaryFor(lang),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: PsColors.ciOrangeSoft,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              g.bodyFor(lang),
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFFCBD5E1),
                height: 1.65,
              ),
            ),
            const SizedBox(height: 22),
            FilledButton(
              onPressed: () => Navigator.pop(context),
              style: FilledButton.styleFrom(
                backgroundColor: PsColors.ciOrange,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 13),
              ),
              child: Text(
                l10n.done,
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
