import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voting/models/district.dart';
import 'package:voting/utils/pdf_exporter.dart';
import 'package:voting/vote_controller/vote_controller.dart';
import 'package:voting/widgets/tab_views/results_tab.dart';

class ResultsScreen extends StatefulWidget {
  final District district;

  const ResultsScreen({super.key, required this.district});

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  late final VoteController controller;

  @override
  void initState() {
    super.initState();
    controller = VoteController(widget.district);
    WidgetsBinding.instance.addPostFrameCallback((_) => controller.init());
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            backgroundColor: Color(0xFF245BFB),
            title: Text(
              "نتائج - ${widget.district.name}",
              style: GoogleFonts.ibmPlexSansArabic(color: Colors.white),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(
                    100,
                  ), // ripple effect rounded
                  onTap: () {
                    var candidatesVots = controller.candidateVoteCounts;
                    final candidates =
                        controller.candidates
                            .map(
                              (c) => {
                                "name": c.name,
                                "nickname": c.nickName,
                                "votes": candidatesVots[c.id] ?? 0,
                              },
                            )
                            .toList();

                    exportVotesPdf(
                      totalVoters: controller.totalRegisteredVoters,
                      votersVoted: controller.allVotes.length,
                      invalidVotes: controller.invalidVotes,
                      validVotes:
                          controller.allVotes.length - controller.invalidVotes,
                      candidates: candidates,
                    );
                  },
                  child: SizedBox(
                    height: kToolbarHeight, // same height as AppBar
                    width: kToolbarHeight, // square button
                    child: Center(
                      child: Image.asset(
                        "assets/images/export_voting.png",
                        height: 45,
                        width: 45,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: ResultsTab(controller: controller),
        );
      },
    );
  }
}
