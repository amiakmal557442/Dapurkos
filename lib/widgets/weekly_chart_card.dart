import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class WeeklyChartCard extends StatelessWidget {
  const WeeklyChartCard({
    super.key,
    required this.dates,
    required this.rates,
    required this.bestStreak,
    required this.totalCompleted,
  });

  final List<DateTime> dates;
  final List<double> rates; // 0.0..1.0
  final int bestStreak;
  final int totalCompleted;

  static const List<String> _dayLabels = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.show_chart_rounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Grafik Mingguan',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Perbandingan 7 hari terakhir',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: isDark
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondaryLight,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.warning.withValues(alpha: 0.16)
                        : AppColors.warningSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        '🔥 Streak',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFB45309),
                        ),
                      ),
                      Text(
                        '$bestStreak hari • $totalCompleted selesai',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF92400E),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 150,
              width: double.infinity,
              child: CustomPaint(
                painter: _SmoothLineChartPainter(
                  rates: rates,
                  lineColor: isDark ? AppColors.primaryLight : AppColors.primary,
                  gridColor: isDark ? AppColors.borderDark : AppColors.borderLight,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(dates.length, (i) {
                final day = dates[i];
                final isLast = i == dates.length - 1;
                return Text(
                  _dayLabels[day.weekday - 1],
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isLast ? FontWeight.w700 : FontWeight.w500,
                    color: isLast
                        ? (isDark ? AppColors.primaryLight : AppColors.primary)
                        : (isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _SmoothLineChartPainter extends CustomPainter {
  _SmoothLineChartPainter({
    required this.rates,
    required this.lineColor,
    required this.gridColor,
  });

  final List<double> rates;
  final Color lineColor;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (rates.length < 2) return;

    const topPadding = 12.0;
    const bottomPadding = 8.0;
    final usableHeight = size.height - topPadding - bottomPadding;

    // Subtle horizontal grid lines
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (int i = 0; i <= 3; i++) {
      final y = topPadding + (usableHeight / 3) * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final points = <Offset>[];
    final stepX = size.width / (rates.length - 1);
    for (int i = 0; i < rates.length; i++) {
      final x = i * stepX;
      final clamped = rates[i].clamp(0.0, 1.0);
      final y = topPadding + usableHeight * (1 - clamped);
      points.add(Offset(x, y));
    }

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      path.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    // Soft gradient fill under curve
    final fillPath = Path.from(path)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, topPadding),
        Offset(0, size.height),
        [
          lineColor.withValues(alpha: 0.28),
          lineColor.withValues(alpha: 0.01),
        ],
      );
    canvas.drawPath(fillPath, fillPaint);

    // Stroke curve
    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, linePaint);

    // Dots
    final dotFill = Paint()..color = lineColor;
    final dotRing = Paint()..color = Colors.white;
    for (int i = 0; i < points.length; i++) {
      final p = points[i];
      final isLast = i == points.length - 1;
      canvas.drawCircle(p, isLast ? 6.0 : 4.2, dotRing);
      canvas.drawCircle(p, isLast ? 4.2 : 2.6, dotFill);
    }
  }

  @override
  bool shouldRepaint(covariant _SmoothLineChartPainter oldDelegate) {
    return oldDelegate.rates != rates ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.gridColor != gridColor;
  }
}
