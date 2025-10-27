import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voting/features/voting/presentation/viewmodels/collection_voting_viewmodel.dart';
import 'package:voting/features/voting/presentation/widgets/voting_tab_bar.dart';
import 'package:voting/features/voting/presentation/widgets/voting_stats_row.dart';
import 'package:voting/features/voting/presentation/widgets/registered_voters_card.dart';
import 'package:voting/features/voting/presentation/widgets/collection_entry_tab.dart' as entry_tab;
import 'package:voting/features/voting/presentation/widgets/collection_votes_tab.dart' as votes_tab;
import 'package:voting/features/voting/presentation/widgets/collection_results_tab.dart' as results_tab;
import 'package:voting/utils/pdf_exporter.dart';
import 'package:voting/widgets/number_input_bottom_sheet.dart';

/// CollectionVotingScreen (Global)
/// Global screen for collection/list voting using CollectionVotingViewModel in global mode.
class CollectionVotingScreen extends StatefulWidget {
  const CollectionVotingScreen({super.key});

  @override
  State<CollectionVotingScreen> createState() => _CollectionVotingScreenState();
}

class _CollectionVotingScreenState extends State<CollectionVotingScreen>
    with TickerProviderStateMixin {
  late final CollectionVotingViewModel vm;
  late final TabController tabController;

  @override
  void initState() {
    super.initState();
    vm = CollectionVotingViewModel.global();
    tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => vm.init());
  }

  @override
  void dispose() {
    tabController.dispose();
    vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: vm,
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
                    _GlobalHeader(
                      title: 'القوائم الحزبية (عام)',
                      subtitle: 'قوائم حزبية',
                      onBack: () => Navigator.pop(context),
                      onExport: _onExport,
                    ),
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: -40,
                      child: VotingStatsRow(
                        invalid: vm.invalidVotes,
                        valid: vm.validVotes,
                        total: vm.totalVotes,
                        onEditInvalid: () => _showInvalidVotesSheet(context),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 45),
                RegisteredVotersCard(
                  count: vm.totalRegisteredVoters,
                  onTap: () => _showRegisteredVotersSheet(context),
                ),
                const SizedBox(height: 8),
                VotingTabBar(controller: tabController),
                const SizedBox(height: 8),
                Expanded(
                  child: TabBarView(
                    controller: tabController,
                    children: [
                      entry_tab.CollectionEntryTab(vm: vm),
                      votes_tab.CollectionVotesTab(vm: vm),
                      results_tab.CollectionResultsTab(vm: vm),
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

  void _onExport() {
    final voteCounts = vm.collectionVoteCounts;
    final items = voteCounts.entries
        .map((e) => {
              'name': vm.nameFor(e.key),
              'nickname': null,
              'votes': e.value,
            })
        .toList();
    exportVotesPdf(
      totalVoters: vm.totalRegisteredVoters,
      votersVoted: vm.totalVotes,
      invalidVotes: vm.invalidVotes,
      validVotes: vm.validVotes,
      candidates: items,
    );
  }

  void _showInvalidVotesSheet(BuildContext context) {
    showNumberInputSheet(
      context: context,
      title: 'عدد الأصوات الباطلة',
      hint: 'أدخل عدد الأصوات الباطلة',
      initialValue: vm.invalidVotes,
      onSave: (newValue) async {
        if (newValue != null) await vm.setInvalidVotes(newValue);
      },
    );
  }

  void _showRegisteredVotersSheet(BuildContext context) {
    showNumberInputSheet(
      context: context,
      title: 'المقيدين في اللجنة الفرعية',
      hint: 'أدخل عدد المقيدين في اللجنة الفرعية',
      initialValue: vm.totalRegisteredVoters,
      onSave: (newValue) async {
        if (newValue != null) await vm.updateTotalRegisteredVoters(newValue);
      },
    );
  }
}

/// Simple header for global collection voting (no district image)
class _GlobalHeader extends StatelessWidget {
  const _GlobalHeader({required this.title, required this.subtitle, required this.onBack, required this.onExport});

  final String title;
  final String subtitle;
  final VoidCallback onBack;
  final VoidCallback onExport;

  @override
  Widget build(BuildContext context) {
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
            onPressed: onBack,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.ibmPlexSansArabic(
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Text(
                  subtitle,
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
            onTap: onExport,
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
}
