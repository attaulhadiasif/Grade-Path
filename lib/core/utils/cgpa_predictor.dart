class CGPAPredictorResult {
  final double requiredGpa;
  final String difficulty;

  CGPAPredictorResult({
    required this.requiredGpa,
    required this.difficulty,
  });
}

class WhatIfResult {
  final double finalCgpa;
  final bool targetAchieved;

  // 👇 NEW
  final double? requiredGpa;
  final String? difficulty;

  WhatIfResult({
    required this.finalCgpa,
    required this.targetAchieved,
    this.requiredGpa,
    this.difficulty,
  });
}

class AdvancedCGPAPredictor {
  /// WHAT-IF calculation + REQUIRED GPA EXPLANATION
  static WhatIfResult simulate({
    required double currentCgpa,
    required double completedCredits,
    required double assumedGpa,
    required double remainingCredits,
    required double targetCgpa,
  }) {
    if (remainingCredits <= 0) {
      return WhatIfResult(
        finalCgpa: currentCgpa,
        targetAchieved: currentCgpa >= targetCgpa,
      );
    }

    final totalCredits = completedCredits + remainingCredits;

    final finalCgpa =
        ((currentCgpa * completedCredits) +
                (assumedGpa * remainingCredits)) /
            totalCredits;

    final achieved = finalCgpa >= targetCgpa;

    double? requiredGpa;
    String? difficulty;

    if (!achieved) {
      requiredGpa =
          (targetCgpa * totalCredits - currentCgpa * completedCredits) /
              remainingCredits;

      if (requiredGpa <= 3.0) {
        difficulty = 'Easy';
      } else if (requiredGpa <= 3.5) {
        difficulty = 'Moderate';
      } else {
        difficulty = 'Hard';
      }
    }

    return WhatIfResult(
      finalCgpa: finalCgpa,
      targetAchieved: achieved,
      requiredGpa: requiredGpa,
      difficulty: difficulty,
    );
  }
}

class CGPAPredictor {
  /// Simple predictor (used elsewhere if needed)
  static CGPAPredictorResult predict({
    required double currentCgpa,
    required double completedCredits,
    required double targetCgpa,
    required double remainingCredits,
  }) {
    if (remainingCredits <= 0) {
      return CGPAPredictorResult(
        requiredGpa: 0,
        difficulty: 'N/A',
      );
    }

    final requiredGpa =
        (targetCgpa * (completedCredits + remainingCredits) -
                currentCgpa * completedCredits) /
            remainingCredits;

    String difficulty;
    if (requiredGpa <= 3.0) {
      difficulty = 'Easy';
    } else if (requiredGpa <= 3.5) {
      difficulty = 'Moderate';
    } else {
      difficulty = 'Hard';
    }

    return CGPAPredictorResult(
      requiredGpa: requiredGpa.clamp(0.0, 4.0),
      difficulty: difficulty,
    );
  }
}
