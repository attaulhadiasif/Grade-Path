import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/grading_system.dart';
import 'grading_system_provider.dart';

class GradingSystemEditorScreen extends ConsumerStatefulWidget {
  const GradingSystemEditorScreen({super.key});

  @override
  ConsumerState<GradingSystemEditorScreen> createState() =>
      _GradingSystemEditorScreenState();
}

class _GradingSystemEditorScreenState
    extends ConsumerState<GradingSystemEditorScreen> {
  late double maxGpa;
  late List<GradeScale> scales;

  static const Color primary = Color(0xFF7C3AED);

  @override
  void initState() {
    super.initState();
    final system = ref.read(gradingSystemProvider);
    maxGpa = system.maxGpa;
    scales = system.scales
        .map((e) => GradeScale(label: e.label, points: e.points))
        .toList();
  }

  void _save() {
    ref.read(gradingSystemProvider.notifier).save(
          GradingSystem(maxGpa: maxGpa, scales: scales),
        );
    Navigator.pop(context);
  }

  void _addGrade() {
    setState(() {
      scales.add(const GradeScale(label: '', points: 0.0));
    });
  }

  void _removeGrade(int index) {
    setState(() => scales.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F3F8),
      appBar: AppBar(
        backgroundColor: primary,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        leading: IconButton(
          icon: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.arrow_back_rounded,
                color: Colors.white, size: 20),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Grading System',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: Colors.white,
            fontSize: 18,
            letterSpacing: -0.3,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: _save,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Save',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: primary,
        elevation: 4,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'Add Grade',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        onPressed: _addGrade,
      ),

      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          // ── Max GPA Card ────────────────────────────────────────
          _SectionLabel(label: 'Configuration'),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.black.withOpacity(0.06)),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: primary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.leaderboard_rounded,
                      size: 18, color: primary),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Maximum GPA',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        'The highest achievable GPA in your system',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.black38,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 72,
                  child: TextFormField(
                    initialValue: maxGpa.toString(),
                    textAlign: TextAlign.center,
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: primary,
                    ),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: primary.withOpacity(0.07),
                      contentPadding:
                          const EdgeInsets.symmetric(vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (v) => maxGpa = double.tryParse(v) ?? maxGpa,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // ── Grade Scales ────────────────────────────────────────
          Row(
            children: [
              const _SectionLabel(label: 'Grade Scales'),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${scales.length} grades',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Column headers
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 60, 6),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    'LABEL',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Colors.black.withOpacity(0.3),
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'POINTS',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Colors.black.withOpacity(0.3),
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Grade rows in a single grouped card
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.black.withOpacity(0.06)),
            ),
            child: scales.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Text(
                        'No grades yet. Tap "Add Grade" to start.',
                        style: TextStyle(
                          color: Colors.black.withOpacity(0.35),
                          fontSize: 13,
                        ),
                      ),
                    ),
                  )
                : Column(
                    children: List.generate(scales.length, (index) {
                      final grade = scales[index];
                      final isLast = index == scales.length - 1;

                      return Column(
                        children: [
                          _GradeRow(
                            grade: grade,
                            index: index,
                            onLabelChanged: (v) {
                              scales[index] =
                                  GradeScale(label: v, points: grade.points);
                            },
                            onPointsChanged: (v) {
                              scales[index] = GradeScale(
                                label: grade.label,
                                points:
                                    double.tryParse(v) ?? grade.points,
                              );
                            },
                            onDelete: () => _removeGrade(index),
                          ),
                          if (!isLast)
                            Divider(
                              height: 1,
                              indent: 56,
                              endIndent: 16,
                              color: Colors.black.withOpacity(0.06),
                            ),
                        ],
                      );
                    }),
                  ),
          ),
        ],
      ),
    );
  }
}

// ── Grade Row ──────────────────────────────────────────────────────────────────

class _GradeRow extends StatelessWidget {
  final GradeScale grade;
  final int index;
  final ValueChanged<String> onLabelChanged;
  final ValueChanged<String> onPointsChanged;
  final VoidCallback onDelete;

  const _GradeRow({
    required this.grade,
    required this.index,
    required this.onLabelChanged,
    required this.onPointsChanged,
    required this.onDelete,
  });

  Color _gradeColor(double points) {
    if (points >= 3.7) return const Color(0xFF34C759);
    if (points >= 3.0) return const Color(0xFF007AFF);
    if (points >= 2.0) return const Color(0xFFFF9500);
    return const Color(0xFFFF3B30);
  }

  @override
  Widget build(BuildContext context) {
    final color = _gradeColor(grade.points);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          // Color dot
          Container(
            width: 10,
            height: 10,
            margin: const EdgeInsets.only(right: 10),
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),

          // Label field
          Expanded(
            flex: 2,
            child: TextFormField(
              initialValue: grade.label,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: Colors.black87,
              ),
              decoration: InputDecoration(
                hintText: 'e.g. A+',
                hintStyle: TextStyle(
                  color: Colors.black.withOpacity(0.25),
                  fontWeight: FontWeight.w400,
                ),
                filled: true,
                fillColor: const Color(0xFFF4F3F8),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: onLabelChanged,
            ),
          ),

          const SizedBox(width: 10),

          // Points field
          Expanded(
            child: TextFormField(
              initialValue: grade.points.toString(),
              textAlign: TextAlign.center,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14,
                color: color,
              ),
              decoration: InputDecoration(
                filled: true,
                fillColor: color.withOpacity(0.08),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: onPointsChanged,
            ),
          ),

          const SizedBox(width: 6),

          // Delete
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, size: 18),
            color: const Color(0xFFFF3B30),
            style: IconButton.styleFrom(
              backgroundColor:
                  const Color(0xFFFF3B30).withOpacity(0.08),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}

// ── Section Label ──────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: Colors.black.withOpacity(0.35),
        letterSpacing: 0.8,
      ),
    );
  }
}