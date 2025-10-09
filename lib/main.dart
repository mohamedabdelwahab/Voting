import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:voting/constants/app_setting.dart';
import 'package:voting/models/vote_models.dart';
import 'package:voting/models/candidate.dart';
import 'package:voting/models/district.dart';
import 'package:voting/models/candidate_collection.dart';
import 'package:voting/models/government.dart';
import 'package:voting/utils/hive_migration.dart';
import 'package:voting/models/individual_vote.dart';
import 'package:voting/models/collection_vote.dart';
import 'screens/voting_home_screen.dart';

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized(); // Make sure Flutter is ready
//   await Hive.initFlutter();
//   Hive.registerAdapter(VoteAdapter());
//   await Hive.openBox('settings'); // Open settings box for storing last vote ID
//   await Hive.openBox<Vote>('votes'); // Open the box
//   runApp(const MyApp());
// }

void registerAdapters() {
  Hive.registerAdapter(GovernmentAdapter());
  Hive.registerAdapter(DistrictAdapter());
  Hive.registerAdapter(CandidateAdapter());
  Hive.registerAdapter(CandidateCollectionAdapter());
  Hive.registerAdapter(VoteAdapter());
  Hive.registerAdapter(IndividualVoteAdapter());
  Hive.registerAdapter(CollectionVoteAdapter());
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  registerAdapters();

  // Initialize app settings
  await AppSettings.init();

  // Check for new build; legacy single 'votes' box may exist
  if (await AppSettings.isNewBuild()) {
    // Best-effort cleanup of old single-box; new scheme uses per-district keys
    if (await Hive.boxExists('votes')) {
      await Hive.deleteBoxFromDisk('votes');
    }
  }

  // Open common boxes
  await Hive.openBox<dynamic>('settings');
  await Hive.openBox<Government>('governments');
  await Hive.openBox<District>('districts');

  // Run migration before accessing any data
  await HiveMigrationHelper.migrateOldData();

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF6C4DFF),
        fontFamily: 'Roboto',
      ),
      title: 'Voting Counter',
      debugShowCheckedModeBanner: false,
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: VotingHomeScreen(),
      ),
    );
  }
}
