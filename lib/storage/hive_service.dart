import 'package:hive/hive.dart';

class HiveService {
  static const String semesterBox = 'semesters';

  static Future<Box> openSemesterBox() async {
    return await Hive.openBox(semesterBox);
  }

  static Box get semester =>
      Hive.box(semesterBox);
}
