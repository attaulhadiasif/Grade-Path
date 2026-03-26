import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/cgpa_calculator.dart';
import '../../core/utils/cgpa_predictor.dart';
import '../semester/semester_provider.dart';

class AdvancedPredictorScreen extends ConsumerStatefulWidget {
  const AdvancedPredictorScreen({super.key});

  @override
  ConsumerState<AdvancedPredictorScreen> createState() =>
      _AdvancedPredictorScreenState();
}

class _AdvancedPredictorScreenState
    extends ConsumerState<AdvancedPredictorScreen>
    with SingleTickerProviderStateMixin {
  final targetController = TextEditingController();
  final remainingSemController = TextEditingController();
  final avgCreditsController = TextEditingController();
  final assumedGpaController = TextEditingController();

  WhatIfResult? result;

  late AnimationController _cgpaController;
  late Animation<double> _cgpaAnimation;

  static const Color primary = Color(0xFF7C3AED);
  static const Color primaryLight = Color(0xFF9F67FF);

  @override
  void initState() {
    super.initState();
    final semesters = ref.read(semesterProvider);
    final currentCgpa = CGPACalculator.calculateCGPA(semesters);

    avgCreditsController.text = '15';
    assumedGpaController.text = currentCgpa.toStringAsFixed(2);

    _cgpaController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _cgpaAnimation = AlwaysStoppedAnimation(currentCgpa);
  }

  @override
  void dispose() {
    targetController.dispose();
    remainingSemController.dispose();
    avgCreditsController.dispose();
    assumedGpaController.dispose();
    _cgpaController.dispose();
    super.dispose();
  }

  void _simulate(double currentCgpa, double completedCredits) {
    final targetCgpa = double.tryParse(targetController.text);
    final remainingSems = int.tryParse(remainingSemController.text);
    final avgCredits = double.tryParse(avgCreditsController.text);
    final assumedGpa = double.tryParse(assumedGpaController.text);

    if (targetCgpa == null ||
        remainingSems == null ||
        avgCredits == null ||
        assumedGpa == null ||
        remainingSems <= 0 ||
        avgCredits <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please fill in all fields with valid values.'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.black87,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    final simulated = AdvancedCGPAPredictor.simulate(
      currentCgpa: currentCgpa,
      completedCredits: completedCredits,
      assumedGpa: assumedGpa,
      remainingCredits: remainingSems * avgCredits,
      targetCgpa: targetCgpa,
    );

    _cgpaAnimation = Tween<double>(
      begin: currentCgpa,
      end: simulated.finalCgpa,
    ).animate(CurvedAnimation(parent: _cgpaController, curve: Curves.easeOutCubic));

    _cgpaController.forward(from: 0);
    setState(() => result = simulated);
  }

  @override
  Widget build(BuildContext context) {
    final semesters = ref.watch(semesterProvider);
    final currentCgpa = CGPACalculator.calculateCGPA(semesters);
    final completedCredits =
        semesters.fold(0.0, (s, sem) => s + sem.totalCredits);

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
        title: const Text(
          'CGPA Predictor',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: Colors.white,
            fontSize: 18,
            letterSpacing: -0.3,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Status Card ────────────────────────────────────────
            _StatusCard(
              currentCgpa: currentCgpa,
              completedCredits: completedCredits,
            ),

            const SizedBox(height: 24),

            // ── Input Section ──────────────────────────────────────
            _SectionLabel(label: 'What-If Scenario'),
            const SizedBox(height: 12),

            _InputCard(
              children: [
                _PredictorField(
                  controller: targetController,
                  label: 'Target CGPA',
                  icon: Icons.flag_rounded,
                  suffix: 'GPA',
                ),
                _Divider(),
                _PredictorField(
                  controller: remainingSemController,
                  label: 'Remaining Semesters',
                  icon: Icons.event_note_rounded,
                  isInt: true,
                ),
                _Divider(),
                _PredictorField(
                  controller: avgCreditsController,
                  label: 'Avg Credits / Semester',
                  icon: Icons.credit_score_rounded,
                ),
                _Divider(),
                _PredictorField(
                  controller: assumedGpaController,
                  label: 'Assumed GPA per Semester',
                  icon: Icons.auto_graph_rounded,
                  suffix: 'GPA',
                ),
              ],
            ),

            const SizedBox(height: 20),

            // ── Action Button ──────────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 54,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [primary, primaryLight],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: primary.withOpacity(0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.bolt_rounded, size: 20),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  label: const Text(
                    'Simulate Scenario',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  onPressed: () => _simulate(currentCgpa, completedCredits),
                ),
              ),
            ),

            const SizedBox(height: 28),

            // ── Result ─────────────────────────────────────────────
            if (result != null) ...[
              _SectionLabel(label: 'Simulation Result'),
              const SizedBox(height: 12),
              _ResultCard(
                result: result!,
                cgpaAnimation: _cgpaAnimation,
                cgpaController: _cgpaController,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Status Card ────────────────────────────────────────────────────────────────

class _StatusCard extends StatelessWidget {
  final double currentCgpa;
  final double completedCredits;

  const _StatusCard({
    required this.currentCgpa,
    required this.completedCredits,
  });

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF7C3AED);
    const primaryLight = Color(0xFF9F67FF);

    return Container(
      width: double.infinity,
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
                child: _HeaderStat(
                  label: 'Current CGPA',
                  value: currentCgpa.toStringAsFixed(2),
                  icon: Icons.school_rounded,
                ),
              ),
              Container(
                width: 1,
                height: 50,
                color: Colors.white.withOpacity(0.2),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 20),
                  child: _HeaderStat(
                    label: 'Credits Done',
                    value: completedCredits.toStringAsFixed(0),
                    icon: Icons.check_circle_outline_rounded,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _HeaderStat({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.white54, size: 14),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(color: Colors.white60, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.w800,
            letterSpacing: -1,
            height: 1.0,
          ),
        ),
      ],
    );
  }
}

// ── Input Card ─────────────────────────────────────────────────────────────────

class _InputCard extends StatelessWidget {
  final List<Widget> children;
  const _InputCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black.withOpacity(0.06)),
      ),
      child: Column(children: children),
    );
  }
}

class _PredictorField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final String? suffix;
  final bool isInt;

  const _PredictorField({
    required this.controller,
    required this.label,
    required this.icon,
    this.suffix,
    this.isInt = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFF7C3AED).withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: const Color(0xFF7C3AED)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: isInt
                  ? TextInputType.number
                  : const TextInputType.numberWithOptions(decimal: true),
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
                suffixText: suffix,
                suffixStyle: TextStyle(
                  color: Colors.black.withOpacity(0.3),
                  fontSize: 13,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      indent: 66,
      endIndent: 16,
      color: Colors.black.withOpacity(0.06),
    );
  }
}

// ── Result Card ────────────────────────────────────────────────────────────────

class _ResultCard extends StatelessWidget {
  final WhatIfResult result;
  final Animation<double> cgpaAnimation;
  final AnimationController cgpaController;

  const _ResultCard({
    required this.result,
    required this.cgpaAnimation,
    required this.cgpaController,
  });

  @override
  Widget build(BuildContext context) {
    final success = result.targetAchieved;
    final Color color =
        success ? const Color(0xFF34C759) : const Color(0xFFFF9500);
    final Color bgColor = success
        ? const Color(0xFF34C759)
        : const Color(0xFFFF9500);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: bgColor.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: bgColor.withOpacity(0.12),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Top banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: bgColor.withOpacity(0.1),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  success
                      ? Icons.check_circle_rounded
                      : Icons.warning_amber_rounded,
                  color: color,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  success ? 'Target Achievable 🎯' : 'Target Not Achievable ⚠️',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // Animated CGPA
                Text(
                  'Projected Final CGPA',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.black.withOpacity(0.4),
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 8),
                AnimatedBuilder(
                  animation: cgpaAnimation,
                  builder: (_, __) => Text(
                    cgpaAnimation.value.toStringAsFixed(2),
                    style: TextStyle(
                      fontSize: 56,
                      fontWeight: FontWeight.w800,
                      color: color,
                      letterSpacing: -2,
                      height: 1.0,
                    ),
                  ),
                ),

                // Progress bar
                const SizedBox(height: 20),
                ClipRRect(
                  borderRadius: BorderRadius.circular(100),
                  child: AnimatedBuilder(
                    animation: cgpaAnimation,
                    builder: (_, __) => LinearProgressIndicator(
                      value: (cgpaAnimation.value / 4.0).clamp(0.0, 1.0),
                      minHeight: 8,
                      backgroundColor: Colors.black.withOpacity(0.06),
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                    ),
                  ),
                ),

                if (!success && result.requiredGpa != null) ...[
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF9500).withOpacity(0.08),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline_rounded,
                            color: Color(0xFFFF9500), size: 18),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Required GPA to hit target',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.black.withOpacity(0.4),
                                ),
                              ),
                              Text(
                                result.requiredGpa!.toStringAsFixed(2),
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFFFF9500),
                                ),
                              ),
                              if (result.difficulty != null)
                                Text(
                                  'Difficulty: ${result.difficulty}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.black.withOpacity(0.4),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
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