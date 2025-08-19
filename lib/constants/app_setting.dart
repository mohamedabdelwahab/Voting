import 'package:hive/hive.dart';

class AppSettings {
  static const String _settingsBoxKey = 'settings';
  static const String _versionKey = 'app_version';
  static const String _currentVersion = '1.0.0'; // Update this on new builds

  static Future<void> init() async {
    await Hive.openBox<dynamic>(_settingsBoxKey);
  }

  static Future<bool> isNewBuild() async {
    final settingsBox = Hive.box<dynamic>(_settingsBoxKey);
    final storedVersion = settingsBox.get(_versionKey, defaultValue: '');

    if (storedVersion != _currentVersion) {
      await settingsBox.put(_versionKey, _currentVersion);
      return true;
    }
    return false;
  }
}
