import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:voting/screens/district_selection_screen.dart';
import 'package:voting/widgets/gradient_text.dart';
import 'package:voting/widgets/tab_views/confirm_dialog.dart';
import 'package:voting/widgets/tab_views/toasts.dart';
import '../widgets/stat_card.dart';
import '../widgets/banner_slider.dart';
import '../widgets/header.dart';
import '../models/slider_data.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:restart_app/restart_app.dart';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';

import 'government_selection_screen.dart';
import 'package:voting/features/voting/presentation/widgets/voting_type_sheet.dart';
import 'package:voting/features/voting/presentation/screens/collection_voting_screen.dart';

class VotingHomeScreen extends StatefulWidget {
  const VotingHomeScreen({super.key});

  @override
  State<VotingHomeScreen> createState() => _VotingHomeScreenState();
}

class _VotingHomeScreenState extends State<VotingHomeScreen> {
  int _currentBanner = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 238, 243, 255),
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 24),
                  Header(),
                  const SizedBox(height: 40),
                  _buildMainButtons(),
                  const SizedBox(height: 35),
                  BannerSlider(
                    sliderData: sliderData,
                    currentBanner: _currentBanner,
                    onBannerChanged: (index, reason) {
                      setState(() {
                        _currentBanner = index;
                      });
                    },
                  ),
                  const SizedBox(height: 24),
                  _buildStatsRow(),
                  const SizedBox(height: 16),
                  Text(
                    "تطبيق غير معتمد للمساعدة على فرز أصوات الانتخابات المصرية",
                    style: GoogleFonts.ibmPlexSansArabic(
                      color: const Color.fromARGB(255, 122, 122, 122),
                      fontSize: 10,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),

            // ✅ Delete Icon
            Positioned(
              top: 8,
              right: 8,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: Colors.red, // text + icon color
                ),
                icon: const Icon(Icons.delete_outline, size: 32),
                label: Text(
                  'محو السجلات',
                  style: GoogleFonts.ibmPlexSansArabic(
                    fontWeight: FontWeight.w400,
                    fontSize: 16,
                  ),
                ),
                onPressed: () {
                  ConfirmDialog.show(
                    context,
                    message:
                        ' هل انت متأكد من حذف البيانات ؟للعلم سيتم اغلاق التطبيق بعد حذف البيانات',
                    confirmText: 'حذف',
                    onConfirm: () async {
                      await clearAppData();
                      await restartApp();
                      AppToast.error(context, 'تم حذف البيانات');
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Row _buildMainButtons() {
    // Define gradients
    final purpleGradient = LinearGradient(
      colors: [
        Color.fromARGB(255, 150, 23, 250),
        Color.fromARGB(255, 36, 91, 251),
      ],
    );

    final blueGradient = LinearGradient(
      colors: [
        Color.fromARGB(255, 150, 23, 250),
        Color.fromARGB(255, 36, 91, 251),
      ],
    );

    return Row(
      children: [
        // First Button (Start Voting)
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: purpleGradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: false,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                    ),
                    builder: (ctx) => VotingTypeSheet(
                      onSelected: (type) {
                        if (type == VotingType.collection) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const Directionality(
                                textDirection: TextDirection.rtl,
                                child: CollectionVotingScreen(),
                              ),
                            ),
                          );
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const Directionality(
                                textDirection: TextDirection.rtl,
                                child: GovernmentSelectionScreen(
                                  showResult: false,
                                  preselectedType: VotingType.individual,
                                ),
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 29),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        "assets/images/start_voting.png",
                        height: 36,
                        width: 36,
                        color: Colors.white,
                      ),
                      SizedBox(height: 8),
                      Text(
                        "بدء عملية الفرز",
                        style: GoogleFonts.ibmPlexSansArabic(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),

        const SizedBox(width: 12),

        // Second Button (View Results)
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: blueGradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: EdgeInsets.all(2), // Border width
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (_) => const Directionality(
                                textDirection: TextDirection.rtl,
                                child: DistrictSelectionScreen(
                                  showResult: true,
                                ),
                              ),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 29),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            "assets/images/voting_result.png",
                            height: 36,
                            width: 36,
                            color: const Color.fromARGB(255, 36, 91, 251),
                          ),
                          SizedBox(height: 8),
                          GradientText(
                            gradient: blueGradient,
                            text: "عرض النتائج السابقة",
                            style: GoogleFonts.ibmPlexSansArabic(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              color: const Color.fromARGB(255, 36, 91, 251),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Row _buildStatsRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        StatCard(
          value: "27/8",
          label: "متاح",
          color: const Color.fromARGB(255, 136, 11, 220),
          image: "assets/images/available_seats.png",
        ),
        StatCard(
          value: "10",
          label: "مرشح",
          color: const Color.fromARGB(255, 0, 117, 255),
          image: "assets/images/candidate.png",
        ),
        StatCard(
          value: "5",
          label: "محافظة",
          color: const Color.fromARGB(255, 14, 174, 0),
          image: "assets/images/government_maps.png",
        ),
      ],
    );
  }

  Future<void> clearAppData() async {
    // Clear Hive data
    await Hive.deleteFromDisk(); // Deletes all Hive data

    // Clear Shared Preferences
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // Clears Shared Preferences
  }

  Future<void> restartApp() async {
    await Restart.restartApp(); // يعمل ريستارت كامل للتطبيق
  }
}
