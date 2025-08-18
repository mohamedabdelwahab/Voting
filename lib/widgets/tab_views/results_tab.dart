import 'package:flutter/material.dart';
import 'package:voting/vote_controller/vote_controller.dart';

class ResultsTab extends StatelessWidget {
  const ResultsTab({super.key, required this.controller});
  final VoteController controller;

  @override
  Widget build(BuildContext context) {
    final total = controller.totalVotes;
    final valid = controller.validVotes;
    final invalid = controller.invalidVotes;

    final counts = controller.candidateVoteCounts;
    final sorted =
        counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Text('إجمالي الأصوات: $total', style: const TextStyle(fontSize: 18)),
        Text('الأصوات الصحيحة: $valid', style: const TextStyle(fontSize: 18)),
        Text('الأصوات الباطلة: $invalid', style: const TextStyle(fontSize: 18)),
        const SizedBox(height: 12),
        const Text(
          'الترتيب:',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ...sorted.map(
          (entry) => Card(
            child: ListTile(
              leading: CircleAvatar(
                child: Text(entry.key.characters.first),
              ), // Display first character of candidate ID
              title: Text(entry.key), // Candidate ID or name
              trailing: Text('${entry.value}'), // Vote count
            ),
          ),
        ),
      ],
    );
  }
}
