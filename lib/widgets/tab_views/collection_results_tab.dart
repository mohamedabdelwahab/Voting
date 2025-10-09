import 'package:flutter/material.dart';
import 'package:voting/vote_controller/collection_vote_controller.dart';
import 'package:voting/widgets/elections_results.dart';

class CollectionResultsTab extends StatelessWidget {
  const CollectionResultsTab({super.key, required this.controller});
  final CollectionVoteController controller;

  @override
  Widget build(BuildContext context) {
    final counts = controller.collectionVoteCounts;
    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final validVotes = counts.values.fold<int>(0, (sum, count) => sum + count);
    final totalVotesCast = controller.totalVotes;
    final invalidVotes = totalVotesCast - validVotes;

    final mapped = sorted.map((e) => {
          'name': controller.nameFor(e.key),
          'votes': e.value,
          'nickname': null,
        }).toList();

    return SingleChildScrollView(
      child: ElectionResultsWidget(
        totalVoters: controller.totalRegisteredVoters,
        votersVoted: totalVotesCast,
        invalidVotes: invalidVotes,
        validVotes: validVotes,
        candidates: mapped,
      ),
    );
  }
}
