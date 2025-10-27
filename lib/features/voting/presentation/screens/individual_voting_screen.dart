import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voting/models/district.dart';
import 'package:voting/features/voting/presentation/viewmodels/individual_voting_viewmodel.dart';
import 'package:voting/features/voting/presentation/widgets/voting_header.dart';
import 'package:voting/features/voting/presentation/widgets/voting_tab_bar.dart';
import 'package:voting/features/voting/presentation/widgets/voting_stats_row.dart';
import 'package:voting/features/voting/presentation/widgets/registered_voters_card.dart';
import 'package:voting/features/voting/presentation/widgets/individual_entry_tab.dart' as entry_tab;
import 'package:voting/features/voting/presentation/widgets/individual_votes_tab.dart' as votes_tab;
import 'package:voting/features/voting/presentation/widgets/individual_results_tab.dart' as results_tab;
import 'package:voting/utils/pdf_exporter.dart';
import 'package:voting/widgets/number_input_bottom_sheet.dart';

/// IndividualVotingScreen (MVVM)
/// Candidate-based (individual/multi-seat) voting using IndividualVotingViewModel.
class IndividualVotingScreen extends StatefulWidget {
  const IndividualVotingScreen({super.key, required this.district});
  final District district;

  @override
  State<IndividualVotingScreen> createState() => _IndividualVotingScreenState();
}

class _IndividualVotingScreenState extends State<IndividualVotingScreen>
    with TickerProviderStateMixin {
  late final IndividualVotingViewModel vm;
  late final TabController tabController;

  @override
  void initState() {
    super.initState();
    vm = IndividualVotingViewModel(widget.district);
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
                    VotingHeader(
                      district: widget.district,
                      subtitle: 'فرز المرشحين',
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
                      entry_tab.IndividualEntryTab(vm: vm),
                      votes_tab.IndividualVotesTab(vm: vm),
                      results_tab.IndividualResultsTab(vm: vm),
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
    final counts = vm.candidateVoteCounts;
    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final mapped = sorted.map((entry) {
      final id = entry.key;
      final candidate = vm.candidates.where((c) => c.id == id).cast<dynamic?>().fold<dynamic?>(null, (prev, c) => c) as dynamic?;
      final name = candidate != null && (candidate.name as String).isNotEmpty ? candidate.name as String : id;
      final nick = candidate != null ? candidate.nickName as String? : null;
      return {
        'name': name,
        'nickname': nick,
        'votes': entry.value,
      };
    }).toList();

    exportVotesPdf(
      totalVoters: vm.totalRegisteredVoters,
      votersVoted: vm.totalVotes,
      invalidVotes: vm.invalidVotes,
      validVotes: vm.validVotes,
      candidates: mapped,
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
