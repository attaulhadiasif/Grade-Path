import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/semester.dart';
import '../settings/grading_system_provider.dart';

class CGPAProgressChart extends ConsumerStatefulWidget {
  final List<Semester> semesters;

  const CGPAProgressChart({
    super.key,
    required this.semesters,
  });

  @override
  ConsumerState<CGPAProgressChart> createState() => _CGPAProgressChartState();
}

class _CGPAProgressChartState extends ConsumerState<CGPAProgressChart>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gradingSystem = ref.watch(gradingSystemProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final List<FlSpot> semesterSpots = [];
    final List<FlSpot> cumulativeSpots = [];

    double cumulativeCredits = 0.0;
    double cumulativeQualityPoints = 0.0;

    for (int i = 0; i < widget.semesters.length; i++) {
      final semester = widget.semesters[i];

      double semesterCredits = 0.0;
      double semesterQualityPoints = 0.0;

      for (final subject in semester.subjects) {
        semesterCredits += subject.creditHours;
        semesterQualityPoints += subject.qualityPoints;

        cumulativeCredits += subject.creditHours;
        cumulativeQualityPoints += subject.qualityPoints;
      }

      final double semesterGpa = semesterCredits > 0
          ? (semesterQualityPoints / semesterCredits).toDouble()
          : 0.0;

      final double cumulativeGpa = cumulativeCredits > 0
          ? (cumulativeQualityPoints / cumulativeCredits).toDouble()
          : 0.0;

      semesterSpots.add(FlSpot((i + 1).toDouble(), semesterGpa));
      cumulativeSpots.add(FlSpot((i + 1).toDouble(), cumulativeGpa));
    }

    if (semesterSpots.isEmpty) return const SizedBox.shrink();

    // Colors
    final primaryColor = colorScheme.primary;
    final accentColor = const Color(0xFFFF6B6B);
    final surfaceColor = isDark
        ? const Color(0xFF1E1E2E)
        : Colors.white;

    // Summary stats
    final latestCgpa = cumulativeSpots.isNotEmpty
        ? cumulativeSpots.last.y
        : 0.0;
    final latestSemGpa = semesterSpots.isNotEmpty
        ? semesterSpots.last.y
        : 0.0;
    final trend = semesterSpots.length > 1
        ? semesterSpots.last.y - semesterSpots[semesterSpots.length - 2].y
        : 0.0;

    return FadeTransition(
      opacity: _fadeAnim,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withOpacity(isDark ? 0.15 : 0.08),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.3 : 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ──────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Academic Progress',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : Colors.black87,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${widget.semesters.length} semester${widget.semesters.length == 1 ? '' : 's'} tracked',
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark
                                ? Colors.white38
                                : Colors.black38,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Trend badge
                  if (semesterSpots.length > 1)
                    _TrendBadge(trend: trend, isDark: isDark),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ── Stat Pills ──────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  _StatPill(
                    label: 'CGPA',
                    value: latestCgpa.toStringAsFixed(2),
                    color: primaryColor,
                    isDark: isDark,
                    max: gradingSystem.maxGpa,
                  ),
                  const SizedBox(width: 10),
                  _StatPill(
                    label: 'Last Sem',
                    value: latestSemGpa.toStringAsFixed(2),
                    color: accentColor,
                    isDark: isDark,
                    max: gradingSystem.maxGpa,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ── Chart ───────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 16, 0),
              child: AspectRatio(
                aspectRatio: 1.65,
                child: LineChart(
                  LineChartData(
                    minX: 1,
                    maxX: widget.semesters.length.toDouble(),
                    minY: 0,
                    maxY: gradingSystem.maxGpa,

                    gridData: FlGridData(
                      show: true,
                      horizontalInterval: 1,
                      verticalInterval: 1,
                      getDrawingHorizontalLine: (_) => FlLine(
                        color: isDark
                            ? Colors.white.withOpacity(0.07)
                            : Colors.black.withOpacity(0.06),
                        strokeWidth: 1,
                        dashArray: [4, 4],
                      ),
                      getDrawingVerticalLine: (_) => FlLine(
                        color: Colors.transparent,
                      ),
                    ),

                    borderData: FlBorderData(show: false),

                    titlesData: FlTitlesData(
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          interval: 1,
                          reservedSize: 30,
                          getTitlesWidget: (value, _) => Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              'S${value.toInt()}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? Colors.white38
                                    : Colors.black38,
                              ),
                            ),
                          ),
                        ),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          interval: 1,
                          reservedSize: 36,
                          getTitlesWidget: (value, _) => Text(
                            value.toStringAsFixed(0),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: isDark
                                  ? Colors.white30
                                  : Colors.black26,
                            ),
                          ),
                        ),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                    ),

                    lineBarsData: [
                      // Cumulative CGPA
                      LineChartBarData(
                        spots: cumulativeSpots,
                        isCurved: true,
                        curveSmoothness: 0.35,
                        barWidth: 3,
                        color: primaryColor,
                        dotData: FlDotData(
                          show: true,
                          getDotPainter: (spot, __, ___, ____) =>
                              FlDotCirclePainter(
                            radius: 4,
                            color: primaryColor,
                            strokeWidth: 2.5,
                            strokeColor: surfaceColor,
                          ),
                        ),
                        belowBarData: BarAreaData(
                          show: true,
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              primaryColor.withOpacity(0.18),
                              primaryColor.withOpacity(0.0),
                            ],
                          ),
                        ),
                      ),

                      // Semester GPA
                      LineChartBarData(
                        spots: semesterSpots,
                        isCurved: true,
                        curveSmoothness: 0.35,
                        barWidth: 2.5,
                        color: accentColor,
                        dashArray: [6, 4],
                        dotData: FlDotData(
                          show: true,
                          getDotPainter: (spot, __, ___, ____) =>
                              FlDotCirclePainter(
                            radius: 3.5,
                            color: accentColor,
                            strokeWidth: 2,
                            strokeColor: surfaceColor,
                          ),
                        ),
                        belowBarData: BarAreaData(show: false),
                      ),
                    ],

                    lineTouchData: LineTouchData(
                      handleBuiltInTouches: true,
                      touchCallback: (event, response) {
                        setState(() {
                        });
                      },
                      touchTooltipData: LineTouchTooltipData(
                     
                        tooltipPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        tooltipMargin: 12,
                        getTooltipColor: (_) => isDark
                            ? const Color(0xFF2A2A3E)
                            : const Color(0xFF1A1A2E),
                        getTooltipItems: (touchedSpots) {
                          return touchedSpots.map((spot) {
                            final isCumulative = spot.barIndex == 0;
                            return LineTooltipItem(
                              '${isCumulative ? '📈 CGPA' : '📊 Sem GPA'}\n',
                              const TextStyle(
                                color: Colors.white60,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                              children: [
                                TextSpan(
                                  text: spot.y.toStringAsFixed(2),
                                  style: TextStyle(
                                    color: isCumulative
                                        ? primaryColor
                                        : accentColor,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            );
                          }).toList();
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // ── Legend ──────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _LegendItem(
                    color: primaryColor,
                    label: 'Cumulative CGPA',
                    dashed: false,
                    isDark: isDark,
                  ),
                  const SizedBox(width: 20),
                  _LegendItem(
                    color: accentColor,
                    label: 'Semester GPA',
                    dashed: true,
                    isDark: isDark,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Sub-widgets ────────────────────────────────────────────────────────────────

class _StatPill extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final bool isDark;
  final double max;

  const _StatPill({
    required this.label,
    required this.value,
    required this.color,
    required this.isDark,
    required this.max,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(isDark ? 0.12 : 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: color.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? Colors.white54 : Colors.black45,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: color,
                    height: 1.1,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              '/ ${max.toStringAsFixed(0)}',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white24 : Colors.black26,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrendBadge extends StatelessWidget {
  final double trend;
  final bool isDark;

  const _TrendBadge({required this.trend, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final isUp = trend >= 0;
    final color = isUp ? const Color(0xFF34C759) : const Color(0xFFFF6B6B);
    final icon = isUp ? '↑' : '↓';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            icon,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 3),
          Text(
            trend.abs().toStringAsFixed(2),
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final bool dashed;
  final bool isDark;

  const _LegendItem({
    required this.color,
    required this.label,
    required this.dashed,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 24,
          child: CustomPaint(
            painter: _LinePainter(color: color, dashed: dashed),
            size: const Size(24, 2),
          ),
        ),
        const SizedBox(width: 7),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isDark ? Colors.white54 : Colors.black54,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _LinePainter extends CustomPainter {
  final Color color;
  final bool dashed;

  _LinePainter({required this.color, required this.dashed});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    if (!dashed) {
      canvas.drawLine(
        Offset(0, size.height / 2),
        Offset(size.width, size.height / 2),
        paint,
      );
    } else {
      double x = 0;
      while (x < size.width) {
        canvas.drawLine(
          Offset(x, size.height / 2),
          Offset((x + 4).clamp(0, size.width), size.height / 2),
          paint,
        );
        x += 7;
      }
    }
  }

  @override
  bool shouldRepaint(_LinePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.dashed != dashed;
}