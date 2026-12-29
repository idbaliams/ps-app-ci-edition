import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/ps_models.dart';
import '../theme/ps_theme.dart';

class CiFlagBadge extends StatelessWidget {
  final String label;
  const CiFlagBadge({super.key, this.label = 'CI Edition'});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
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
                  color: Color(0xFFFF8200),
                  child: SizedBox(width: 5, height: 10),
                ),
                ColoredBox(
                  color: Colors.white,
                  child: SizedBox(width: 5, height: 10),
                ),
                ColoredBox(
                  color: Color(0xFF009E60),
                  child: SizedBox(width: 5, height: 10),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF7DD3FC),
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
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
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: PsColors.border),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 76,
            height: 76,
            child: CustomPaint(
              painter: _RingPainter(pct / 100.0),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'LVL',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: PsColors.textMuted,
                        letterSpacing: 1,
                      ),
                    ),
                    Text(
                      '$level',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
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
                    const Icon(
                      Icons.emoji_events_rounded,
                      color: PsColors.psElectric,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Trophies',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 6),
                    if (isRealSynced)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: PsColors.online.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: const Text(
                          'PSN LIVE',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: PsColors.online,
                          ),
                        ),
                      ),
                    const Spacer(),
                    Text(
                      '$total total',
                      style: const TextStyle(
                        fontSize: 11,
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
          color: Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(12),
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

class _RingPainter extends CustomPainter {
  final double fraction;
  _RingPainter(this.fraction);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 5;
    final bgPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6;
    final fgPaint = Paint()
      ..color = PsColors.psElectric
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, bgPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * fraction.clamp(0.05, 1.0),
      false,
      fgPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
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
    this.height = 128,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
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
              size: 86,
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
                      _chip('PSN CARD', Colors.white, PsColors.psDeep)
                    else ...[
                      if (platforms.contains('PS5'))
                        _chip('PS5', Colors.white, Colors.black),
                      if (platforms.contains('PS5') &&
                          platforms.contains('PS4'))
                        const SizedBox(width: 4),
                      if (platforms.contains('PS4'))
                        _chip('PS4', PsColors.psBlue, Colors.white),
                    ],
                    const Spacer(),
                    if (discountPercent > 0)
                      _chip('-$discountPercent%', PsColors.psElectric, Colors.black),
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
                      color: Colors.black.withValues(alpha: 0.35),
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
        borderRadius: BorderRadius.circular(6),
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
        console.isAwake ? PsColors.online : const Color(0xFFF59E0B);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: PsColors.cardAlt,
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
              color: PsColors.psBlue.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.tv_rounded,
              color: PsColors.psElectric,
              size: 24,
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
                        color: console.isPs5 ? Colors.white : PsColors.psBlue,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        console.isPs5 ? 'PS5' : 'PS4',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w900,
                          color: console.isPs5 ? Colors.black : Colors.white,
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
              backgroundColor: PsColors.psBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            icon: const Icon(Icons.power_settings_new_rounded, size: 15),
            label: const Text(
              'Wake',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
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
