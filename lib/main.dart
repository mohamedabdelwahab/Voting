import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:voting/constants/app_setting.dart';
import 'package:voting/models/vote_models.dart';
import 'screens/voting_home_screen.dart';

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized(); // Make sure Flutter is ready
//   await Hive.initFlutter();
//   Hive.registerAdapter(VoteAdapter());
//   await Hive.openBox('settings'); // Open settings box for storing last vote ID
//   await Hive.openBox<Vote>('votes'); // Open the box
//   runApp(const MyApp());
// }

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // Make sure Flutter is ready
  await Hive.initFlutter();
  Hive.registerAdapter(VoteAdapter());

  // Initialize app settings
  await AppSettings.init();

  // Check for new build
  if (await AppSettings.isNewBuild()) {
    await Hive.deleteBoxFromDisk(
      'votes',
    ); // Delete the votes box for new builds
  }
  await Hive.openBox<dynamic>('settings');

  await Hive.openBox<Vote>('votes'); // Open the votes box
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
