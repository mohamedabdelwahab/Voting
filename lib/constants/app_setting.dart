import 'package:hive/hive.dart';

class AppSettings {
  static const String _settingsBoxKey = 'settings';
  static const String _versionKey = 'app_version';
  static const String _currentVersion = '1.0.0'; // Update this on new builds

  static Future<void> init() async {
    await Hive.openBox<String>(_settingsBoxKey);
  }

  static Future<bool> isNewBuild() async {
    final settingsBox = Hive.box<String>(_settingsBoxKey);
    final storedVersion = settingsBox.get(_versionKey, defaultValue: '');

    if (storedVersion != _currentVersion) {
      settingsBox.put(_versionKey, _currentVersion);
      return true; // Indicate that this is a new build
    }
    return false; // No new build
  }
}
