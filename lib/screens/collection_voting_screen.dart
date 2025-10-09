import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voting/models/candidate_collection.dart';
import 'package:voting/models/district.dart';
import 'package:voting/vote_controller/collection_vote_controller.dart';
import 'package:voting/widgets/number_input_bottom_sheet.dart';
import 'package:voting/widgets/total_enrolled.dart';
import 'package:voting/widgets/stat_box.dart';
import 'package:voting/widgets/tab_views/collection_entry_tab.dart';
import 'package:voting/widgets/tab_views/collection_votes_tab.dart';
import 'package:voting/widgets/tab_views/collection_results_tab.dart';
import 'package:voting/utils/pdf_exporter.dart';

/// Screen for collection-based (list/party) voting.
class CollectionVotingScreen extends StatefulWidget {
  const CollectionVotingScreen({super.key, required this.district});

  final District district;

  @override
  State<CollectionVotingScreen> createState() => _CollectionVotingScreenState();
}

class _CollectionVotingScreenState extends State<CollectionVotingScreen>
    with TickerProviderStateMixin {
  late final CollectionVoteController controller;
  late final TabController tabController;

  @override
  void initState() {
    super.initState();
    controller = CollectionVoteController(widget.district);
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
    final collections =
        widget.district.candidateCollections ?? const <CandidateCollection>[];
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Scaffold(
          resizeToAvoidBottomInset: true,
          backgroundColor: const Color(0xFFF3F6FB),
          body: SafeArea(
            child: Column(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    _buildHeader(),
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: -40,
                      child: _buildStatsRow(),
                    ),
                  ],
                ),
                const SizedBox(height: 45),
                CommitteeInfoCard(
                  title: "المقيدين في اللجنة الفرعية",
                  count: controller.totalRegisteredVoters,
                  onButtonTap: () => _showRegisteredVotersSheet(context),
                ),
                const SizedBox(height: 8),
                _buildTabBar(),
                const SizedBox(height: 8),
                Expanded(
                  child: TabBarView(
                    controller: tabController,
                    children: [
                      CollectionEntryTab(controller: controller, collections: collections),
                      CollectionVotesTab(controller: controller),
                      CollectionResultsTab(controller: controller),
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

  Widget _buildRegisteredVotersCard(BuildContext context) {
    return ListTile(
      tileColor: Colors.white,
      title: Text(
        'المقيدين في اللجنة الفرعية (${controller.totalRegisteredVoters})',
        style: GoogleFonts.ibmPlexSansArabic(),
      ),
      trailing: ElevatedButton(
        onPressed: () => _showRegisteredVotersSheet(context),
        child: const Text('إدخال'),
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
            Tab(text: 'إحصاء الاصوات'),
            Tab(text: 'الأصوات'),
            Tab(text: 'النتائج'),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.only(top: 8, right: 8, left: 16, bottom: 70),
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF245BFB), Color(0xFF9617FA)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            color: Colors.white,
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 4),
          Image.asset(
            "assets/images/${widget.district.icon}.jpg",
            height: 70,
            width: 70,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.district.name,
                  style: GoogleFonts.ibmPlexSansArabic(
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Text(
                  "قوائم حزبية",
                  style: GoogleFonts.ibmPlexSansArabic(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: const Color.fromARGB(255, 243, 243, 245),
                  ),
                ),
              ],
            ),
          ),
          InkWell(
            onTap: () {
              var voteCounts = controller.collectionVoteCounts;
              final items = voteCounts.entries
                  .map((e) => {
                        "name": controller.nameFor(e.key),
                        "nickname": null,
                        "votes": e.value,
                      })
                  .toList();
              exportVotesPdf(
                totalVoters: controller.totalRegisteredVoters,
                votersVoted: controller.allVotes.length,
                invalidVotes: controller.invalidVotes,
                validVotes: controller.allVotes.length - controller.invalidVotes,
                candidates: items,
              );
            },
            child: Image.asset(
              "assets/images/export_voting.png",
              height: 44,
              width: 44,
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
              icon: InkWell(
                onTap: () => _showInvalidVotesSheet(context),
                child: Image.asset(
                  height: 40,
                  width: 40,
                  "assets/images/edit.png",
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

  void _showInvalidVotesSheet(BuildContext context) {
    showNumberInputSheet(
      context: context,
      title: 'عدد الأصوات الباطلة',
      hint: 'أدخل عدد الأصوات الباطلة',
      initialValue: controller.invalidVotes,
      onSave: (newValue) async {
        if (newValue != null) await controller.setInvalidVotes(newValue);
      },
    );
  }

  void _showRegisteredVotersSheet(BuildContext context) {
    showNumberInputSheet(
      context: context,
      title: 'المقيدين في اللجنة الفرعية',
      hint: 'أدخل عدد المقيدين في اللجنة الفرعية',
      initialValue: controller.totalRegisteredVoters,
      onSave: (newValue) async {
        if (newValue != null)
          await controller.updateTotalRegisteredVoters(newValue);
      },
    );
  }
}
