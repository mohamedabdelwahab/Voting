import 'package:flutter/material.dart';
import 'package:voting/features/voting/presentation/viewmodels/collection_voting_viewmodel.dart';
import 'package:voting/widgets/elections_results.dart';

/// CollectionResultsTab
/// Aggregated per-list results rendered via ElectionResultsWidget.
class CollectionResultsTab extends StatelessWidget {
  const CollectionResultsTab({super.key, required this.vm});
  final CollectionVotingViewModel vm;

  @override
  Widget build(BuildContext context) {
    final counts = vm.collectionVoteCounts;
    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final validVotes = counts.values.fold<int>(0, (sum, count) => sum + count);
    final totalVotesCast = vm.totalVotes;
    final invalidVotes = totalVotesCast - validVotes;

    final mapped = sorted.map((e) => {
          'name': vm.nameFor(e.key),
          'votes': e.value,
          'nickname': null,
        }).toList();

    return SingleChildScrollView(
      child: ElectionResultsWidget(
        totalVoters: vm.totalRegisteredVoters,
        votersVoted: totalVotesCast,
        invalidVotes: invalidVotes,
        validVotes: validVotes,
        candidates: mapped,
      ),
    );
  }
}
