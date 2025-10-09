import 'package:flutter/material.dart';
import 'package:voting/vote_controller/individual_vote_controller.dart';
import 'package:voting/models/candidate.dart';
import 'package:voting/widgets/elections_results.dart';

class IndividualResultsTab extends StatelessWidget {
  const IndividualResultsTab({super.key, required this.controller});
  final IndividualVoteController controller;

  @override
  Widget build(BuildContext context) {
    final counts = controller.candidateVoteCounts;
    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final validVotes = counts.values.fold<int>(0, (sum, count) => sum + count);
    final totalVotesCast = controller.totalVotes;
    final invalidVotes = totalVotesCast - validVotes;

    final mappedCandidates = sorted.map((entry) {
      final candidate = controller.candidates.firstWhere(
        (c) => c.id == entry.key,
        orElse: () => Candidate(
          id: entry.key,
          name: 'Unknown Candidate',
          nickName: 'Unknown',
        ),
      );

      return {
        "name": candidate.name,
        "votes": entry.value,
        "nickname": candidate.nickName,
      };
    }).toList();

    return SingleChildScrollView(
      child: ElectionResultsWidget(
        totalVoters: controller.totalRegisteredVoters,
        votersVoted: totalVotesCast,
        invalidVotes: invalidVotes,
        validVotes: validVotes,
        candidates: mappedCandidates,
      ),
    );
  }
}
