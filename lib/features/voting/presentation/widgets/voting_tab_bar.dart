import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// VotingTabBar
/// Styled tab bar used across voting screens (3 tabs).
class VotingTabBar extends StatelessWidget {
  const VotingTabBar({super.key, required this.controller});

  final TabController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Container(
        padding: const EdgeInsets.all(8),
        height: 53,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(32),
        ),
        child: TabBar(
          dividerHeight: 0,
          controller: controller,
          indicator: BoxDecoration(
            color: const Color(0xFF7B5CFF),
            borderRadius: BorderRadius.circular(32),
          ),
          indicatorSize: TabBarIndicatorSize.tab,
          labelPadding: EdgeInsets.zero,
          labelColor: Colors.white,
          labelStyle: GoogleFonts.ibmPlexSansArabic(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          unselectedLabelColor: const Color.fromARGB(255, 69, 69, 69),
          tabs: const [
            Tab(text: 'إحصاء الاصوات'),
            Tab(text: 'الأصوات'),
            Tab(text: 'النتائج'),
          ],
        ),
      ),
    );
  }
}
