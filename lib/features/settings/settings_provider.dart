import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../../core/models/app_settings.dart';

final settingsProvider =
    NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

class SettingsNotifier extends Notifier<AppSettings> {
  late Box box;

  @override
  AppSettings build() {
    box = Hive.box('settings');

    final stored = box.get('app');
    if (stored == null) {
      final defaults = AppSettings(
        avgCreditsPerSemester: 15,
      );
      box.put('app', defaults.toMap());
      return defaults;
    }

    return AppSettings.fromMap(Map.from(stored));
  }

  void setAvgCredits(double value) {
    state = AppSettings(
      avgCreditsPerSemester: value,
    );
    _save();
  }

  void _save() {
    box.put('app', state.toMap());
  }
}
