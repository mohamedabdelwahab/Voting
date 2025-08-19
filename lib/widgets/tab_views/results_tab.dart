import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voting/vote_controller/vote_controller.dart';
import 'package:voting/widgets/gradient_text.dart';

class ResultsTab extends StatelessWidget {
  const ResultsTab({super.key, required this.controller});
  final VoteController controller;

  @override
  Widget build(BuildContext context) {
    final counts = controller.candidateVoteCounts;
    final sorted =
        counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        const Text(
          'الترتيب',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),

        // Using GridView for 2-column layout
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1,
          children:
              sorted.asMap().entries.map((entry) {
                final rank = entry.key;
                final candidateId = entry.value.key;
                final votes = entry.value.value;
                final isWinner = rank == 0;

                final candidate = controller.candidates.firstWhere(
                  (c) => c.id == candidateId,
                );

                return Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                  decoration: BoxDecoration(
                    gradient:
                        isWinner
                            ? const LinearGradient(
                              colors: [
                                Color.fromARGB(255, 150, 23, 250),
                                Color.fromARGB(255, 17, 15, 0),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                            : null,
                    color: isWinner ? null : Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x14000000),
                        blurRadius: 8,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Image.asset(
                        "assets/images/man_candidate.png",
                        height: 40,
                        width: 40,
                      ),
                      const SizedBox(height: 10),
                      // Candidate name
                      isWinner
                          ? Text(
                            candidate.name,
                            style: GoogleFonts.ibmPlexSansArabic(
                              fontWeight: FontWeight.w700,
                              fontSize: 18,
                              color: Colors.white,
                            ),
                          )
                          : GradientText(
                            gradient: const LinearGradient(
                              colors: [
                                Color.fromARGB(255, 150, 23, 250),
                                Color.fromARGB(255, 36, 91, 251),
                              ],
                            ),
                            text: candidate.name,
                            style: GoogleFonts.ibmPlexSansArabic(
                              fontWeight: FontWeight.w700,
                              fontSize: 18,
                            ),
                          ),
                      const SizedBox(height: 6),
                      // Vote count
                      isWinner
                          ? Text(
                            '$votes',
                            style: GoogleFonts.ibmPlexSansArabic(
                              fontWeight: FontWeight.w700,
                              fontSize: 18,
                              color: Colors.white,
                            ),
                          )
                          : GradientText(
                            gradient: const LinearGradient(
                              colors: [
                                Color.fromARGB(255, 150, 23, 250),
                                Color.fromARGB(255, 36, 91, 251),
                              ],
                            ),
                            text: '$votes',
                            style: GoogleFonts.ibmPlexSansArabic(
                              fontWeight: FontWeight.w700,
                              fontSize: 18,
                            ),
                          ),
                      Text(
                        'صوت',
                        style: GoogleFonts.ibmPlexSansArabic(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color:
                              isWinner
                                  ? Colors.white
                                  : const Color.fromARGB(255, 69, 69, 69),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
        ),
      ],
    );
  }
}
