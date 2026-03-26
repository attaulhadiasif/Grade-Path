import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/cgpa_calculator.dart';
import '../../core/utils/cgpa_predictor.dart';
import '../semester/semester_provider.dart';
import '../settings/settings_provider.dart';
import 'advanced_predictor_screen.dart';

class CGPAPredictorScreen extends ConsumerStatefulWidget {
  const CGPAPredictorScreen({super.key});

  @override
  ConsumerState<CGPAPredictorScreen> createState() =>
      _CGPAPredictorScreenState();
}

class _CGPAPredictorScreenState
    extends ConsumerState<CGPAPredictorScreen> {
  final targetController = TextEditingController();
  final remainingSemController = TextEditingController();

  CGPAPredictorResult? result;

  final Color primary = const Color(0xFF7C3AED);

  @override
  void dispose() {
    targetController.dispose();
    remainingSemController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final semesters = ref.watch(semesterProvider);
    final settings = ref.watch(settingsProvider);

    final currentCgpa = CGPACalculator.calculateCGPA(semesters);
    final completedCredits =
        semesters.fold(0.0, (sum, s) => sum + s.totalCredits);

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: primary,
        title: const Text(
          'CGPA Predictor',
          style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ===== CURRENT STATUS CARD =====
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    primary,
                    primary.withOpacity(0.85),
                  ],
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: primary.withOpacity(0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Current CGPA',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: currentCgpa),
                    duration: const Duration(milliseconds: 800),
                    builder: (context, value, _) {
                      return Text(
                        value.toStringAsFixed(2),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // ===== TARGET PLANNING =====
            _sectionTitle('Target Planning'),

            _field(
              controller: targetController,
              label: 'Target CGPA',
              suffix: 'GPA',
            ),

            const SizedBox(height: 14),

            _field(
              controller: remainingSemController,
              label: 'Remaining Semesters',
              isInt: true,
            ),

            const SizedBox(height: 8),

            Text(
              'Average Credits per Semester: ${settings.avgCreditsPerSemester}',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 13,
              ),
            ),

            const SizedBox(height: 24),

            // ===== BUTTONS =====
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.insights_outlined),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  final targetCgpa =
                      double.tryParse(targetController.text);
                  final remainingSems =
                      int.tryParse(remainingSemController.text);

                  if (targetCgpa == null ||
                      remainingSems == null ||
                      remainingSems <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please enter valid values'),
                      ),
                    );
                    return;
                  }

                  final remainingCredits =
                      remainingSems * settings.avgCreditsPerSemester;

                  setState(() {
                    result = CGPAPredictor.predict(
                      currentCgpa: currentCgpa,
                      completedCredits: completedCredits,
                      targetCgpa: targetCgpa,
                      remainingCredits: remainingCredits,
                    );
                  });
                },
                label: const Text(
                  'Predict Required GPA',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.tune),
                style: OutlinedButton.styleFrom(
                  foregroundColor: primary,
                  side: BorderSide(color: primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AdvancedPredictorScreen(),
                    ),
                  );
                },
                label: const Text(
                  'Advanced Predictor',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),

            const SizedBox(height: 28),

            // ===== RESULT =====
            if (result != null) _resultCard(result!),
          ],
        ),
      ),
    );
  }

  // ================= UI HELPERS =================

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    String? suffix,
    bool isInt = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: isInt
          ? TextInputType.number
          : const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        suffixText: suffix,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }

  Widget _resultCard(CGPAPredictorResult result) {
    final color = _difficultyColor(result.difficulty);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            Icons.insights,
            size: 46,
            color: color,
          ),
          const SizedBox(height: 10),
          const Text(
            'Required GPA',
            style: TextStyle(fontSize: 14),
          ),
          const SizedBox(height: 6),
          Text(
            result.requiredGpa.toStringAsFixed(2),
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Difficulty: ${result.difficulty}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  Color _difficultyColor(String difficulty) {
    switch (difficulty) {
      case 'Easy':
        return Colors.green;
      case 'Moderate':
        return Colors.orange;
      default:
        return Colors.red;
    }
  }
}
