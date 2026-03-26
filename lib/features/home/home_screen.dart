import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gradepath/features/settings/settings_screen.dart';

import '../predictor/cgpa_predictor_screen.dart';
import '../../core/models/semester.dart';
import '../../core/utils/cgpa_calculator.dart';
import '../semester/semester_detail_screen.dart';
import '../semester/semester_provider.dart';
import '../analytics/cgpa_progress_chart.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final semesters = ref.watch(semesterProvider);
    final cgpa = CGPACalculator.calculateCGPA(semesters);

    const primary = Color(0xFF7C3AED);
    const primaryLight = Color(0xFF9F67FF);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F3F8),

      // ── App Bar ──────────────────────────────────────────────────
      appBar: AppBar(
        elevation: 0,
        backgroundColor: primary,
        surfaceTintColor: Colors.transparent,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.school_rounded, size: 16, color: Colors.white),
            ),
            const SizedBox(width: 8),
            const Text(
              'GradePath',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: Colors.white,
                fontSize: 18,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),
        centerTitle: true,
        leading: _AppBarButton(
          icon: Icons.insights_rounded,
          tooltip: 'Predict CGPA',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CGPAPredictorScreen()),
          ),
        ),
        actions: [
          _AppBarButton(
            icon: Icons.settings_outlined,
            tooltip: 'Settings',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),

      // ── FAB ─────────────────────────────────────────────────────
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: primary,
        elevation: 4,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'Add Semester',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        onPressed: () {
          ref.read(semesterProvider.notifier).addSemester(
                Semester(
                  title: 'Semester ${semesters.length + 1}',
                  subjects: const [],
                ),
              );
        },
      ),

      body: CustomScrollView(
        slivers: [
          // ── CGPA Hero Card ───────────────────────────────────────
          SliverToBoxAdapter(
            child: _CGPAHeroCard(
              cgpa: cgpa,
              semesterCount: semesters.length,
              primary: primary,
              primaryLight: primaryLight,
            ),
          ),

          // ── Chart ────────────────────────────────────────────────
          if (semesters.length >= 2)
            SliverToBoxAdapter(
              child: CGPAProgressChart(semesters: semesters),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 4)),

          // ── Section Header ───────────────────────────────────────
          if (semesters.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                child: Row(
                  children: [
                    Text(
                      'Semesters',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.black.withOpacity(0.35),
                        letterSpacing: 0.8,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${semesters.length} total',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // ── Empty State ──────────────────────────────────────────
          if (semesters.isEmpty)
            const SliverFillRemaining(
              child: _EmptyState(),
            )

          // ── Semester List ────────────────────────────────────────
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _SemesterCard(
                    semester: semesters[index],
                    index: index,
                    primary: primary,
                    onDelete: () =>
                        ref.read(semesterProvider.notifier).removeSemester(index),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            SemesterDetailScreen(semesterIndex: index),
                      ),
                    ),
                  ),
                  childCount: semesters.length,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── App Bar Button ─────────────────────────────────────────────────────────────

class _AppBarButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _AppBarButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
        ),
      ),
    );
  }
}

// ── CGPA Hero Card ─────────────────────────────────────────────────────────────

class _CGPAHeroCard extends StatelessWidget {
  final double cgpa;
  final int semesterCount;
  final Color primary;
  final Color primaryLight;

  const _CGPAHeroCard({
    required this.cgpa,
    required this.semesterCount,
    required this.primary,
    required this.primaryLight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primary, primaryLight],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Decorative circles
          Positioned(
            right: -20,
            top: -20,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.08),
              ),
            ),
          ),
          Positioned(
            right: 30,
            bottom: -30,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.06),
              ),
            ),
          ),

          // Content
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Current CGPA',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: cgpa),
                      duration: const Duration(milliseconds: 900),
                      curve: Curves.easeOut,
                      builder: (context, value, _) => Text(
                        value.toStringAsFixed(2),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 48,
                          fontWeight: FontWeight.w800,
                          height: 1.0,
                          letterSpacing: -1,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        semesterCount == 0
                            ? 'No semesters yet'
                            : '$semesterCount semester${semesterCount == 1 ? '' : 's'} completed',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // GPA Ring
              _GpaRing(cgpa: cgpa, maxGpa: 4.0),
            ],
          ),
        ],
      ),
    );
  }
}

// ── GPA Ring ───────────────────────────────────────────────────────────────────

class _GpaRing extends StatelessWidget {
  final double cgpa;
  final double maxGpa;

  const _GpaRing({required this.cgpa, required this.maxGpa});

  @override
  Widget build(BuildContext context) {
    final fraction = (cgpa / maxGpa).clamp(0.0, 1.0);

    return SizedBox(
      width: 80,
      height: 80,
      child: Stack(
        alignment: Alignment.center,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: fraction),
            duration: const Duration(milliseconds: 1000),
            curve: Curves.easeOut,
            builder: (context, value, _) => CircularProgressIndicator(
              value: value,
              strokeWidth: 6,
              backgroundColor: Colors.white.withOpacity(0.2),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(Colors.white),
              strokeCap: StrokeCap.round,
            ),
          ),
          Text(
            '${(fraction * 100).toInt()}%',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Semester Card ──────────────────────────────────────────────────────────────

class _SemesterCard extends StatelessWidget {
  final Semester semester;
  final int index;
  final Color primary;
  final VoidCallback onDelete;
  final VoidCallback onTap;

  const _SemesterCard({
    required this.semester,
    required this.index,
    required this.primary,
    required this.onDelete,
    required this.onTap,
  });

  Color _gpaColor(double gpa) {
    if (gpa >= 3.5) return const Color(0xFF34C759);
    if (gpa >= 3.0) return const Color(0xFF007AFF);
    if (gpa >= 2.0) return const Color(0xFFFF9500);
    return const Color(0xFFFF3B30);
  }

  @override
  Widget build(BuildContext context) {
    final gpa = semester.gpa;
    final gpaColor = _gpaColor(gpa);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        elevation: 0,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.black.withOpacity(0.06),
                width: 1,
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                // Index badge
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),

                // Title & subjects
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        semester.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${semester.subjects.length} subject${semester.subjects.length == 1 ? '' : 's'}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.black.withOpacity(0.4),
                        ),
                      ),
                    ],
                  ),
                ),

                // GPA chip
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: gpaColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    gpa.toStringAsFixed(2),
                    style: TextStyle(
                      color: gpaColor,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ),

                const SizedBox(width: 4),

                // Delete
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded,
                      color: Color(0xFFFF3B30), size: 20),
                  onPressed: onDelete,
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFFFF3B30).withOpacity(0.08),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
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
}

// ── Empty State ────────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: const Color(0xFF7C3AED).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.school_outlined,
                size: 48,
                color: Color(0xFF7C3AED),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'No semesters yet',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Colors.black87,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Tap "Add Semester" below to start\ntracking your academic progress.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.black.withOpacity(0.4),
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}