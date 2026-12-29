import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/ps_models.dart';
import '../theme/ps_theme.dart';

/// Signature PlayStation DualSense lightbar glowing in Côte d'Ivoire flag colors.
class CiLightbar extends StatelessWidget {
  final double height;
  const CiLightbar({super.key, this.height = 2.5});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: PsColors.ciLightbarGradient,
      ),
    );
  }
}

class CiFlagBadge extends StatelessWidget {
  final String label;
  const CiFlagBadge({super.key, this.label = 'CI Edition'});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ColoredBox(
                  color: PsColors.ciOrange,
                  child: SizedBox(width: 5, height: 10),
                ),
                ColoredBox(
                  color: PsColors.ciWhite,
                  child: SizedBox(width: 5, height: 10),
                ),
                ColoredBox(
                  color: PsColors.ciGreen,
                  child: SizedBox(width: 5, height: 10),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Official PlayStation App style circular icon button used in top app bar.
class PsCircleIconBtn extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final bool showBadge;
  final Color? badgeColor;

  const PsCircleIconBtn({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.showBadge = false,
    this.badgeColor,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(999),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: PsColors.card,
                shape: BoxShape.circle,
                border: Border.all(color: PsColors.border),
              ),
              child: Icon(icon, size: 19, color: Colors.white),
            ),
            if (showBadge)
              Positioned(
                right: 1,
                top: 1,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: badgeColor ?? PsColors.ciOrange,
                    shape: BoxShape.circle,
                    border: Border.all(color: PsColors.bg, width: 1.5),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class TrophySummaryCard extends StatelessWidget {
  final int level;
  final int progress;
  final int platinum;
  final int gold;
  final int silver;
  final int bronze;
  final bool isRealSynced;

  const TrophySummaryCard({
    super.key,
    required this.level,
    required this.progress,
    required this.platinum,
    required this.gold,
    required this.silver,
    required this.bronze,
    required this.isRealSynced,
  });

  @override
  Widget build(BuildContext context) {
    final total = platinum + gold + silver + bronze;
    final pct = progress > 0 ? progress : ((total * 13) % 85) + 12;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: PsColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: PsColors.border),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 72,
            height: 72,
            child: CustomPaint(
              painter: _CiRingPainter(pct / 100.0),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      size: 13,
                      color: PsColors.ciOrange,
                    ),
                    Text(
                      '$level',
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'Trophies',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 6),
                    if (isRealSynced)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: PsColors.ciGreen.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: const Text(
                          'PSN LIVE',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: PsColors.ciGreenBright,
                          ),
                        ),
                      ),
                    const Spacer(),
                    Text(
                      '$total total',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: PsColors.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _medalTile('PLAT', platinum, PsColors.platinum),
                    const SizedBox(width: 6),
                    _medalTile('GOLD', gold, PsColors.gold),
                    const SizedBox(width: 6),
                    _medalTile('SILV', silver, PsColors.silver),
                    const SizedBox(width: 6),
                    _medalTile('BRNZ', bronze, PsColors.bronze),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _medalTile(String label, int count, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.045),
          borderRadius: BorderRadius.circular(11),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '$count',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CiRingPainter extends CustomPainter {
  final double fraction;
  _CiRingPainter(this.fraction);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 5;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final bgPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.5;

    final fgPaint = Paint()
      ..shader = const SweepGradient(
        colors: [
          PsColors.ciOrange,
          PsColors.ciWhite,
          PsColors.ciGreen,
          PsColors.ciOrange,
        ],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.5
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, bgPaint);
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * fraction.clamp(0.08, 1.0),
      false,
      fgPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CiRingPainter oldDelegate) =>
      oldDelegate.fraction != fraction;
}

class GameBoxArt extends StatelessWidget {
  final String title;
  final List<String> platforms;
  final int accentFrom;
  final int accentTo;
  final String badge;
  final int discountPercent;
  final String category;
  final double height;

  const GameBoxArt({
    super.key,
    required this.title,
    required this.platforms,
    required this.accentFrom,
    required this.accentTo,
    this.badge = '',
    this.discountPercent = 0,
    this.category = 'game',
    this.height = 124,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(accentFrom), Color(accentTo)],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -12,
            bottom: -12,
            child: Icon(
              Icons.sports_esports_rounded,
              size: 82,
              color: Colors.white.withValues(alpha: 0.10),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (category == 'psplus')
                      _chip('PS PLUS', const Color(0xFFFACC15), Colors.black)
                    else if (category == 'card')
                      _chip('PSN CARD', Colors.white, Colors.black)
                    else ...[
                      if (platforms.contains('PS5'))
                        _chip('PS5', Colors.white, Colors.black),
                      if (platforms.contains('PS5') &&
                          platforms.contains('PS4'))
                        const SizedBox(width: 4),
                      if (platforms.contains('PS4'))
                        _chip('PS4', PsColors.ciOrange, Colors.black),
                    ],
                    const Spacer(),
                    if (discountPercent > 0)
                      _chip('-$discountPercent%', PsColors.ciGreen, Colors.white),
                  ],
                ),
                const Spacer(),
                if (badge.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(bottom: 4),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.40),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      badge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.w900,
          color: fg,
        ),
      ),
    );
  }
}

class ConsoleTileCard extends StatelessWidget {
  final DiscoveredConsole console;
  final VoidCallback onWake;
  final VoidCallback? onRemove;

  const ConsoleTileCard({
    super.key,
    required this.console,
    required this.onWake,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor =
        console.isAwake ? PsColors.ciGreenBright : PsColors.ciOrange;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: PsColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: statusColor.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.tv_rounded,
              color: statusColor,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: console.isPs5 ? Colors.white : PsColors.ciOrange,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        console.isPs5 ? 'PS5' : 'PS4',
                        style: const TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w900,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        console.hostName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  '${console.ip} · ${console.statusText}',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (console.runningAppName.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Running: ${console.runningAppName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: PsColors.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton.icon(
            onPressed: onWake,
            style: FilledButton.styleFrom(
              backgroundColor: PsColors.ciGreen,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            icon: const Icon(Icons.power_settings_new_rounded, size: 15),
            label: const Text(
              'Wake',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
            ),
          ),
          if (onRemove != null) ...[
            const SizedBox(width: 4),
            IconButton(
              onPressed: onRemove,
              icon: const Icon(Icons.close_rounded, size: 18),
              color: PsColors.textMuted,
              visualDensity: VisualDensity.compact,
            ),
          ],
        ],
      ),
    );
  }
}
