import 'package:hive/hive.dart';
import 'package:voting/models/district.dart';
import 'package:voting/models/government.dart';

class HiveMigrationHelper {
  /// Run once during startup to migrate legacy data to new structure
  static Future<void> migrateOldData() async {
    // Open boxes lazily; if they don't exist yet, Hive will create them empty
    final districtBox = await Hive.openBox<District>('districts');
    final governmentsBox = await Hive.openBox<Government>('governments');

    // Group existing districts by inferred government
    final Map<String, List<District>> grouped = {};

    for (final key in districtBox.keys) {
      final district = districtBox.get(key);
      if (district != null) {
        // Ensure governmentId exists
        final govId = district.governmentId.isEmpty
            ? 'default_government'
            : district.governmentId;
        grouped.putIfAbsent(govId, () => []).add(district);

        if (district.governmentId.isEmpty) {
          district.governmentId = govId;
          await district.save();
        }
      }
    }

    // Create governments for grouped districts
    for (final entry in grouped.entries) {
      final govId = entry.key;
      if (!governmentsBox.containsKey(govId)) {
        final gov = Government(
          id: govId,
          name: govId.capitalize(),
          districts: entry.value,
        );
        await governmentsBox.put(govId, gov);
      }
    }

    // Optional: fix legacy votes if a box exists under some legacy key pattern
    // Not strictly needed as our Vote adapter is backward compatible.

    // ignore: avoid_print
    print('✅ Hive migration complete: ${grouped.length} governments created.');
  }
}

extension StringCapitalize on String {
  String capitalize() => isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';
}
