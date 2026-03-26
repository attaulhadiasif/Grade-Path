import 'subject.dart';

class Semester {
  final String title;
  final List<Subject> subjects;

  Semester({
    required this.title,
    required this.subjects,
  });

  // ===== HIVE SERIALIZATION =====
  Map<String, dynamic> toMap() => {
        'title': title,
        'subjects': subjects.map((s) => s.toMap()).toList(),
      };

  factory Semester.fromMap(Map map) => Semester(
        title: map['title'],
        subjects: (map['subjects'] as List)
            .map((s) => Subject.fromMap(s))
            .toList(),
      );

  // ===== DERIVED VALUES =====
  double get totalCredits =>
      subjects.fold(0.0, (sum, s) => sum + s.creditHours);

  double get gpa {
    if (subjects.isEmpty || totalCredits == 0) return 0.0;

    final totalQualityPoints =
        subjects.fold(0.0, (sum, s) => sum + s.qualityPoints);

    return totalQualityPoints / totalCredits;
  }

  // ===== COPYWITH (NEW) =====
  Semester copyWith({
    String? title,
    List<Subject>? subjects,
  }) {
    return Semester(
      title: title ?? this.title,
      subjects: subjects ?? this.subjects,
    );
  }
}
