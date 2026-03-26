class AppSettings {
  final double avgCreditsPerSemester;

  const AppSettings({
    required this.avgCreditsPerSemester,
  });

  Map<String, dynamic> toMap() => {
        'avgCredits': avgCreditsPerSemester,
      };

  factory AppSettings.fromMap(Map map) => AppSettings(
        avgCreditsPerSemester:
            (map['avgCredits'] as num?)?.toDouble() ?? 15,
      );
}
