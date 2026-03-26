import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/grading_system.dart';
import '../../core/models/subject.dart';
import '../settings/grading_system_provider.dart';
import 'semester_provider.dart';

class SemesterDetailScreen extends ConsumerWidget {
  final int semesterIndex;

  const SemesterDetailScreen({
    super.key,
    required this.semesterIndex,
  });

  static const Color primary = Color(0xFF7C3AED);
  static const Color primaryLight = Color(0xFF9F67FF);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final semesters = ref.watch(semesterProvider);
    final gradingSystem = ref.watch(gradingSystemProvider);
    final semester = semesters[semesterIndex];

    final totalCredits = semester.subjects.fold<double>(
      0,
      (sum, s) => sum + s.creditHours,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF4F3F8),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: primary,
        surfaceTintColor: Colors.transparent,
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
        title: Text(
          semester.title,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: Colors.white,
            fontSize: 18,
            letterSpacing: -0.3,
          ),
        ),
        centerTitle: true,
      ),

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: primary,
        elevation: 4,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'Add Subject',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        onPressed: () => _showSubjectDialog(context, ref),
      ),

      body: Column(
        children: [
          // ── GPA Hero Card ──────────────────────────────────────
          _GpaHeroCard(
            gpa: semester.gpa,
            totalCredits: totalCredits,
            subjectCount: semester.subjects.length,
          ),

          const SizedBox(height: 4),

          // ── Section label ──────────────────────────────────────
          if (semester.subjects.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
              child: Row(
                children: [
                  Text(
                    'SUBJECTS',
                    style: TextStyle(
                      fontSize: 12,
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
                      '${semester.subjects.length} total',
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

          // ── Subject List / Empty State ─────────────────────────
          Expanded(
            child: semester.subjects.isEmpty
                ? _EmptyState(onAdd: () => _showSubjectDialog(context, ref))
                : ListView.builder(
                    padding:
                        const EdgeInsets.fromLTRB(16, 8, 16, 100),
                    itemCount: semester.subjects.length,
                    itemBuilder: (context, index) {
                      final subject = semester.subjects[index];
                      final gradeLabel = gradingSystem.scales
                          .firstWhere(
                            (g) => g.points == subject.gradePoint,
                            orElse: () => gradingSystem.scales.last,
                          )
                          .label;

                      return _SubjectCard(
                        subject: subject,
                        gradeLabel: gradeLabel,
                        onEdit: () => _showSubjectDialog(
                          context,
                          ref,
                          subject: subject,
                          subjectIndex: index,
                        ),
                        onDelete: () => ref
                            .read(semesterProvider.notifier)
                            .removeSubject(semesterIndex, index),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _showSubjectDialog(
    BuildContext context,
    WidgetRef ref, {
    Subject? subject,
    int? subjectIndex,
  }) {
    final gradingSystem = ref.read(gradingSystemProvider);
    final nameController =
        TextEditingController(text: subject?.name ?? '');
    final creditController = TextEditingController(
      text: subject?.creditHours.toString() ?? '',
    );
    final double selectedPoints =
        subject?.gradePoint ?? gradingSystem.scales.first.points;

    showDialog(
      context: context,
      builder: (_) => _SubjectDialog(
        isEdit: subject != null,
        nameController: nameController,
        creditController: creditController,
        selectedPoints: selectedPoints,
        gradingSystem: gradingSystem,
        onSave: (name, credits, points) {
          final newSubject = Subject(
            name: name,
            creditHours: credits,
            gradePoint: points,
          );
          final notifier = ref.read(semesterProvider.notifier);
          if (subjectIndex == null) {
            notifier.addSubject(semesterIndex, newSubject);
          } else {
            notifier.updateSubject(semesterIndex, subjectIndex, newSubject);
          }
        },
      ),
    );
  }
}

// ── GPA Hero Card ──────────────────────────────────────────────────────────────

class _GpaHeroCard extends StatelessWidget {
  final double gpa;
  final double totalCredits;
  final int subjectCount;

  const _GpaHeroCard({
    required this.gpa,
    required this.totalCredits,
    required this.subjectCount,
  });

  Color _gpaColor(double gpa) {
    if (gpa >= 3.5) return const Color(0xFF34C759);
    if (gpa >= 3.0) return const Color(0xFF007AFF);
    if (gpa >= 2.0) return const Color(0xFFFF9500);
    return const Color(0xFFFF3B30);
  }

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF7C3AED);
    const primaryLight = Color(0xFF9F67FF);
    final gpaColor = _gpaColor(gpa);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primary, primaryLight],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -16,
            top: -16,
            child: Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.08),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.grade_rounded,
                            color: Colors.white54, size: 14),
                        const SizedBox(width: 5),
                        const Text(
                          'Semester GPA',
                          style: TextStyle(
                              color: Colors.white60, fontSize: 12),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      gpa.toStringAsFixed(2),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 48,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1,
                        height: 1.0,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _StatChip(
                          icon: Icons.credit_score_rounded,
                          label: '${totalCredits.toStringAsFixed(0)} credits',
                        ),
                        const SizedBox(width: 8),
                        _StatChip(
                          icon: Icons.menu_book_rounded,
                          label: '$subjectCount subjects',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // GPA color ring
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: gpaColor.withOpacity(0.2),
                  border: Border.all(
                    color: gpaColor.withOpacity(0.5),
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Text(
                    _gpaLabel(gpa),
                    style: TextStyle(
                      color: gpaColor,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _gpaLabel(double gpa) {
    if (gpa >= 3.7) return 'A+';
    if (gpa >= 3.5) return 'A';
    if (gpa >= 3.0) return 'B+';
    if (gpa >= 2.5) return 'B';
    if (gpa >= 2.0) return 'C';
    return 'D';
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _StatChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white70, size: 12),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Subject Card ───────────────────────────────────────────────────────────────

class _SubjectCard extends StatelessWidget {
  final Subject subject;
  final String gradeLabel;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _SubjectCard({
    required this.subject,
    required this.gradeLabel,
    required this.onEdit,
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
    final gradeColor = _gradeColor(subject.gradePoint);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onEdit,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.black.withOpacity(0.06),
              ),
            ),
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                // Grade badge
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: gradeColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: gradeColor.withOpacity(0.25),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      gradeLabel,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: gradeColor,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),

                // Name & credits
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subject.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${subject.creditHours.toStringAsFixed(0)} credit hrs  ·  ${subject.gradePoint.toStringAsFixed(1)} pts',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.black.withOpacity(0.4),
                        ),
                      ),
                    ],
                  ),
                ),

                // Actions
                IconButton(
                  icon: const Icon(Icons.edit_rounded, size: 18),
                  color: const Color(0xFF7C3AED),
                  style: IconButton.styleFrom(
                    backgroundColor:
                        const Color(0xFF7C3AED).withOpacity(0.08),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: onEdit,
                ),
                const SizedBox(width: 6),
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
          ),
        ),
      ),
    );
  }
}

// ── Empty State ────────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;

  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: const Color(0xFF7C3AED).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.menu_book_outlined,
                size: 44,
                color: Color(0xFF7C3AED),
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'No subjects yet',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Colors.black87,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Tap "Add Subject" to start building\nthis semester\'s record.',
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

// ── Subject Dialog ─────────────────────────────────────────────────────────────

class _SubjectDialog extends StatefulWidget {
  final bool isEdit;
  final TextEditingController nameController;
  final TextEditingController creditController;
  final double selectedPoints;
  final GradingSystem gradingSystem; // ✅ properly typed
  final void Function(String name, double credits, double points) onSave;

  const _SubjectDialog({
    required this.isEdit,
    required this.nameController,
    required this.creditController,
    required this.selectedPoints,
    required this.gradingSystem,
    required this.onSave,
  });

  @override
  State<_SubjectDialog> createState() => _SubjectDialogState();
}

class _SubjectDialogState extends State<_SubjectDialog> {
  late double _selectedPoints;

  @override
  void initState() {
    super.initState();
    _selectedPoints = widget.selectedPoints;
  }

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF7C3AED);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    widget.isEdit
                        ? Icons.edit_rounded
                        : Icons.add_rounded,
                    color: primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  widget.isEdit ? 'Edit Subject' : 'Add Subject',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Fields in a card
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF4F3F8),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _DialogField(
                    controller: widget.nameController,
                    label: 'Subject Name',
                    icon: Icons.menu_book_rounded,
                  ),
                  Divider(
                    height: 1,
                    indent: 56,
                    endIndent: 16,
                    color: Colors.black.withOpacity(0.08),
                  ),
                  _DialogField(
                    controller: widget.creditController,
                    label: 'Credit Hours',
                    icon: Icons.credit_score_rounded,
                    isDecimal: true,
                  ),
                  Divider(
                    height: 1,
                    indent: 56,
                    endIndent: 16,
                    color: Colors.black.withOpacity(0.08),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 4),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: primary.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.grade_rounded,
                              size: 18, color: primary),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: DropdownButtonFormField<double>(
                            value: _selectedPoints,
                            decoration: InputDecoration(
                              labelText: 'Grade',
                              labelStyle: TextStyle(
                                fontSize: 13,
                                color: Colors.black.withOpacity(0.4),
                              ),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                  vertical: 14),
                            ),
                            // ✅ GradeScale is now a known type — no dynamic
                            items: widget.gradingSystem.scales
                                .map((GradeScale g) {
                              return DropdownMenuItem<double>(
                                value: g.points,
                                child: Text('${g.label} — ${g.points}'),
                              );
                            }).toList(),
                            onChanged: (double? v) {
                              if (v != null) {
                                setState(() => _selectedPoints = v);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      side: BorderSide(
                          color: Colors.black.withOpacity(0.12)),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.black54),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      final name =
                          widget.nameController.text.trim();
                      final credits = double.tryParse(
                          widget.creditController.text);
                      if (name.isEmpty ||
                          credits == null ||
                          credits <= 0) return;
                      widget.onSave(name, credits, _selectedPoints);
                      Navigator.of(context).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Save',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Dialog Field ───────────────────────────────────────────────────────────────

class _DialogField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool isDecimal;

  const _DialogField({
    required this.controller,
    required this.label,
    required this.icon,
    this.isDecimal = false,
  });

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF7C3AED);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: primary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: isDecimal
                  ? const TextInputType.numberWithOptions(decimal: true)
                  : TextInputType.text,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
              decoration: InputDecoration(
                labelText: label,
                labelStyle: TextStyle(
                  fontSize: 13,
                  color: Colors.black.withOpacity(0.4),
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}