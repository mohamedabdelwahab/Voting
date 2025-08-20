import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:voting/models/district.dart';
import 'package:voting/utils/pdf_exporter.dart';
import 'package:voting/vote_controller/vote_controller.dart';
import 'package:voting/widgets/number_input_bottom_sheet.dart';
import 'package:voting/widgets/tab_views/entry_tab.dart';
import 'package:voting/widgets/tab_views/results_tab.dart';
import 'package:voting/widgets/tab_views/votes_tab.dart';
import 'package:voting/widgets/total_enrolled.dart';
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
                  onButtonTap:
                      () => showCommitteCountSheet(context, controller),
                ),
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
      padding: const EdgeInsets.only(top: 10, right: 10, left: 10, bottom: 70),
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
                        widget.district.name,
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

                // زر التصدير PDF
                InkWell(
                  onTap: () {
                    var candidatesVots = controller.candidateVoteCounts;
                    final candidates =
                        controller.candidates
                            .map(
                              (c) => {
                                "name": c.name,
                                "nickname": c.nickName,
                                "votes": candidatesVots[c.id] ?? 0,
                              },
                            )
                            .toList();

                    // Example usage
                    exportVotesPdf(
                      totalVoters: controller.totalRegisteredVoters,
                      votersVoted: controller.allVotes.length,
                      invalidVotes: controller.invalidVotes,
                      validVotes:
                          controller.allVotes.length - controller.invalidVotes,
                      candidates: candidates,
                    );
                  },
                  child: Image.asset(
                    "assets/images/export_voting.png",
                    height: 44,
                    width: 44,
                  ),
                ),

                // const SizedBox(width: 8),
                // Image.asset(
                //   "assets/images/edit_voting.png",
                //   height: 44,
                //   width: 44,
                // ),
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
              icon: InkWell(
                onTap: () {
                  showInvalidVotesSheet(context, controller);
                },
                child: Image.asset(
                  height: 40,
                  width: 40,
                  "assets/images/edit.png",
                ), // Replace with your desired icon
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

  void showInvalidVotesSheet(BuildContext context, VoteController controller) {
    showNumberInputSheet(
      context: context,
      title: "عدد الأصوات الباطلة",
      hint: "أدخل عدد الأصوات الباطلة",
      initialValue: controller.invalidVotes,
      onSave: (newValue) async {
        if (newValue != null) await controller.setInvalidVotes(newValue);
      },
    );
  }

  void showCommitteCountSheet(BuildContext context, VoteController controller) {
    showNumberInputSheet(
      context: context,
      title: "المقيدين في اللجنة الفرعية",
      hint: "أدخل عدد المقيدين في اللجنة الفرعية",
      initialValue: controller.totalRegisteredVoters,
      onSave: (newValue) async {
        if (newValue != null) {
          try {
            await controller.updateTotalRegisteredVoters(newValue);

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text("تم تحديث عدد المقيدين إلى $newValue"),
                duration: const Duration(seconds: 2),
              ),
            );
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text("فشل في حفظ البيانات: ${e.toString()}"),
                duration: const Duration(seconds: 3),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      },
    );
  }

  void showNumberInputSheet({
    required BuildContext context,
    required String title,
    required String hint,
    required int? initialValue,
    required Future<void> Function(int?) onSave,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return NumberInputBottomSheet(
          title: title,
          hintText: hint,
          initialValue: initialValue,
          onSave: onSave,
        );
      },
    );
  }
}
