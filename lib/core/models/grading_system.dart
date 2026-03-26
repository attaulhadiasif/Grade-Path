class GradeScale {
  final String label;
  final double points;

  const GradeScale({
    required this.label,
    required this.points,
  });

  Map<String, dynamic> toMap() => {
        'label': label,
        'points': points,
      };

  factory GradeScale.fromMap(Map map) => GradeScale(
        label: map['label'],
        points: (map['points'] as num).toDouble(),
      );
}

class GradingSystem {
  final double maxGpa;
  final List<GradeScale> scales;

  const GradingSystem({
    required this.maxGpa,
    required this.scales,
  });

  Map<String, dynamic> toMap() => {
        'maxGpa': maxGpa,
        'scales': scales.map((e) => e.toMap()).toList(),
      };

  factory GradingSystem.fromMap(Map map) => GradingSystem(
        maxGpa: (map['maxGpa'] as num).toDouble(),
        scales: (map['scales'] as List)
            .map((e) => GradeScale.fromMap(e))
            .toList(),
      );
}
