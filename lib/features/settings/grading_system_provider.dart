import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../../core/models/grading_system.dart';

final gradingSystemProvider =
    NotifierProvider<GradingSystemNotifier, GradingSystem>(
  GradingSystemNotifier.new,
);

class GradingSystemNotifier extends Notifier<GradingSystem> {
  late Box box;

  @override
  GradingSystem build() {
    box = Hive.box('settings');

    final stored = box.get('grading');
    if (stored != null) {
      return GradingSystem.fromMap(Map.from(stored));
    }

    // DEFAULT SYSTEM (4.0)
    return const GradingSystem(
      maxGpa: 4.0,
      scales: [
        GradeScale(label: 'A', points: 4.0),
        GradeScale(label: 'B+', points: 3.5),
        GradeScale(label: 'B', points: 3.0),
        GradeScale(label: 'C+', points: 2.5),
        GradeScale(label: 'C', points: 2.0),
        GradeScale(label: 'D+', points: 1.5),
        GradeScale(label: 'D', points: 1.0),
        GradeScale(label: 'F', points: 0.0),
      ],
    );
  }

  void save(GradingSystem system) {
    state = system;
    box.put('grading', system.toMap());
  }
}
