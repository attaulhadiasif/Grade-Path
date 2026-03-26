import '../models/semester.dart';

class CGPACalculator {
  static double calculateCGPA(List<Semester> semesters) {
    double totalCredits = 0;
    double totalQualityPoints = 0;

    for (final semester in semesters) {
      for (final subject in semester.subjects) {
        totalCredits += subject.creditHours;
        totalQualityPoints += subject.qualityPoints;
      }
    }

    if (totalCredits == 0) return 0.0;

    return totalQualityPoints / totalCredits;
  }
}
