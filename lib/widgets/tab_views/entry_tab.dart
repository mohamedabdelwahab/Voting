import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voting/vote_controller/vote_controller.dart';
import 'package:voting/widgets/candidate_card.dart';

class EntryTab extends StatelessWidget {
  const EntryTab({super.key, required this.controller});
  final VoteController controller;

  @override
  Widget build(BuildContext context) {
    final isSaving = controller.isSaving;
    final items = controller.candidates;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.only(top: 8),
              itemCount: items.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.9,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemBuilder: (context, index) {
                final c = items[index];
                return AbsorbPointer(
                  absorbing: isSaving,
                  child: Opacity(
                    opacity: isSaving ? 0.6 : 1,
                    child: CandidateCard(
                      votes: controller.candidateVoteCounts[c.id] ?? 0,
                      candidate: c,
                      onAdd: () {
                        controller.increment(c.id); // Directly increment
                      },
                      onRemove: () {
                        controller.decrement(c.id); // Directly decrement
                      },
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          AbsorbPointer(
            absorbing: isSaving,
            child: Opacity(
              opacity: isSaving ? 0.6 : 1,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 50, // add horizontal padding for nicer look
                  ),
                  backgroundColor: const Color.fromARGB(255, 153, 4, 4),
                ),
                onPressed: controller.addInvalid,
                child: Text(
                  'إبطال صوت',
                  style: GoogleFonts.ibmPlexSansArabic(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                    color: const Color.fromARGB(255, 238, 243, 255),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
