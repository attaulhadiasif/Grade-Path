import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../../core/models/semester.dart';
import '../../core/models/subject.dart';

final semesterProvider =
    NotifierProvider<SemesterNotifier, List<Semester>>(
  SemesterNotifier.new,
);

class SemesterNotifier extends Notifier<List<Semester>> {
  late Box box;

  @override
  List<Semester> build() {
    box = Hive.box('semesters');

    final stored = box.get('list') as List?;
    if (stored == null) return [];

    return stored.map((e) => Semester.fromMap(e)).toList();
  }

  void _save() {
    box.put('list', state.map((s) => s.toMap()).toList());
  }

  // ===== SEMESTER OPS =====
  void addSemester(Semester semester) {
    state = [...state, semester];
    _save();
  }

  void removeSemester(int index) {
    final updated = [...state]..removeAt(index);
    state = updated;
    _save();
  }

  void clearAll() {
    state = [];
    _save();
  }

  // ===== SUBJECT OPS =====
  void addSubject(int semesterIndex, Subject subject) {
    final semesters = [...state];
    final semester = semesters[semesterIndex];

    semesters[semesterIndex] = semester.copyWith(
      subjects: [...semester.subjects, subject],
    );

    state = semesters;
    _save();
  }

  void updateSubject(
    int semesterIndex,
    int subjectIndex,
    Subject updatedSubject,
  ) {
    final semesters = [...state];
    final semester = semesters[semesterIndex];

    final updatedSubjects = [...semester.subjects];
    updatedSubjects[subjectIndex] = updatedSubject;

    semesters[semesterIndex] =
        semester.copyWith(subjects: updatedSubjects);

    state = semesters;
    _save();
  }

  void removeSubject(int semesterIndex, int subjectIndex) {
    final semesters = [...state];
    final semester = semesters[semesterIndex];

    final updatedSubjects = [...semester.subjects]
      ..removeAt(subjectIndex);

    semesters[semesterIndex] =
        semester.copyWith(subjects: updatedSubjects);

    state = semesters;
    _save();
  }
}
