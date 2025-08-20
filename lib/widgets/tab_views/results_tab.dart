import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voting/models/candidate.dart';
import 'package:voting/vote_controller/vote_controller.dart';
import 'package:voting/widgets/elections_results.dart';
import 'package:voting/widgets/gradient_text.dart';

class ResultsTab extends StatelessWidget {
  const ResultsTab({super.key, required this.controller});
  final VoteController controller;

  @override
  Widget build(BuildContext context) {
    final counts = controller.candidateVoteCounts;
    final sorted =
        counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    // Calculate statistics from controller data
    final validVotes = counts.values.fold<int>(0, (sum, count) => sum + count);
    final totalVotesCast =
        controller.totalVotes; // Use total votes cast, not registered voters
    final invalidVotes = totalVotesCast - validVotes;

    final mappedCandidates =
        sorted.map((entry) {
          final candidate = controller.candidates.firstWhere(
            (c) => c.id == entry.key,
            orElse:
                () => Candidate(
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
        totalVoters:
            controller.totalRegisteredVoters, // Total registered voters
        votersVoted: totalVotesCast, // Total votes actually cast
        invalidVotes: invalidVotes,
        validVotes: validVotes,
        candidates: mappedCandidates,
      ),
    );
  }
}
