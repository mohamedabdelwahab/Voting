import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voting/models/district.dart';
import 'package:voting/vote_controller/vote_controller.dart';
import 'package:voting/widgets/tab_views/entry_tab.dart';
import 'package:voting/widgets/tab_views/results_tab.dart';
import 'package:voting/widgets/tab_views/votes_tab.dart';
import '../widgets/stat_box.dart';

class VotingScreen extends StatefulWidget {
  const VotingScreen({super.key, required this.district});

  final District district;

  @override
  State<VotingScreen> createState() => _VotingScreenState();
}

class _VotingScreenState extends State<VotingScreen>
    with TickerProviderStateMixin {
  late final VoteController controller;
  late final TabController tabController;

  @override
  void initState() {
    super.initState();
    controller = VoteController(widget.district);
    tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => controller.init());
  }

  @override
  void dispose() {
    controller.dispose();
    tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: const Color(0xFFF3F6FB),
          body: SafeArea(
            // 👈 applied here once
            child: Column(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Header with gradient
                    _buildHeader(),

                    // Floating Stats Row
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: -40,
                      child: _buildStatsRow(),
                    ),
                  ],
                ),

                const SizedBox(height: 45),
                const SizedBox(height: 8),
                _buildTabBar(),
                const SizedBox(height: 8),
                Expanded(
                  child: TabBarView(
                    controller: tabController,
                    children: [
                      EntryTab(controller: controller),
                      VotesTab(controller: controller),
                      ResultsTab(controller: controller),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.only(top: 10, right: 10, left: 10, bottom: 60),
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF245BFB), Color(0xFF9617FA)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            color: Colors.white,
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Row(
              children: [
                Image.asset(
                  "assets/images/" + widget.district.icon + ".jpg",
                  height: 70,
                  width: 70,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.district.name, // ✅ from District
                        style: GoogleFonts.ibmPlexSansArabic(
                          fontSize: 23,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        "عدد المقاعد (${widget.district.seats})",
                        style: GoogleFonts.ibmPlexSansArabic(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: const Color.fromARGB(255, 243, 243, 245),
                        ),
                      ),
                    ],
                  ),
                ),
                Image.asset(
                  "assets/images/export_voting.png",
                  height: 44,
                  width: 44,
                ),
                const SizedBox(width: 8),
                Image.asset(
                  "assets/images/edit_voting.png",
                  height: 44,
                  width: 44,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: StatBox(
              title: 'الأصوات الباطلة',
              value: controller.invalidVotes.toString(),
              color: const Color.fromARGB(255, 153, 4, 4),
              decoration: const BoxDecoration(
                color: Color.fromARGB(255, 254, 242, 242),
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
            ),
          ),
          Expanded(
            child: StatBox(
              title: 'الأصوات الصحيحة',
              value: controller.validVotes.toString(),
              color: const Color.fromARGB(255, 14, 174, 0),
              decoration: const BoxDecoration(
                color: Color.fromARGB(255, 240, 253, 244),
              ),
            ),
          ),
          Expanded(
            child: StatBox(
              title: 'إجمالي الأصوات',
              value: controller.totalVotes.toString(),
              color: Colors.black,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  bottomLeft: Radius.circular(20),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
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
          controller: tabController,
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
            Tab(text: 'إدخال الاصوات'),
            Tab(text: 'الأصوات'),
            Tab(text: 'النتائج'),
          ],
        ),
      ),
    );
  }
}
