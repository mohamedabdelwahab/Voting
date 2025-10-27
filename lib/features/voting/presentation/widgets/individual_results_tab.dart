import 'package:flutter/material.dart';
import 'package:voting/features/voting/presentation/viewmodels/individual_voting_viewmodel.dart';
import 'package:voting/models/candidate.dart';
import 'package:voting/widgets/elections_results.dart';

/// IndividualResultsTab (MVVM)
/// Aggregated per-candidate results rendered via ElectionResultsWidget.
class IndividualResultsTab extends StatelessWidget {
  const IndividualResultsTab({super.key, required this.vm});
  final IndividualVotingViewModel vm;

  @override
  Widget build(BuildContext context) {
    final counts = vm.candidateVoteCounts;
    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final validVotes = counts.values.fold<int>(0, (sum, count) => sum + count);
    final totalVotesCast = vm.totalVotes;
    final invalidVotes = totalVotesCast - validVotes;

    final mappedCandidates = sorted.map((entry) {
      final candidate = vm.candidates.firstWhere(
        (c) => c.id == entry.key,
        orElse: () => Candidate(
          id: entry.key,
          name: entry.key,
          nickName: '',
        ),
      );

      return {
        'name': candidate.name,
        'votes': entry.value,
        'nickname': candidate.nickName,
      };
    }).toList();

    return SingleChildScrollView(
      child: ElectionResultsWidget(
        totalVoters: vm.totalRegisteredVoters,
        votersVoted: totalVotesCast,
        invalidVotes: invalidVotes,
        validVotes: validVotes,
        candidates: mappedCandidates,
      ),
    );
  }
}
