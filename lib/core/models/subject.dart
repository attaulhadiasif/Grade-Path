class Subject {
  final String name;
  final double creditHours;
  final double gradePoint;

  Subject({
    required this.name,
    required this.creditHours,
    required this.gradePoint,
  });

  double get qualityPoints => creditHours * gradePoint;

  Map<String, dynamic> toMap() => {
        'name': name,
        'creditHours': creditHours,
        'gradePoint': gradePoint,
      };

  factory Subject.fromMap(Map map) => Subject(
        name: map['name'] as String,
        creditHours: (map['creditHours'] as num).toDouble(),
        gradePoint: (map['gradePoint'] as num).toDouble(),
      );
}
