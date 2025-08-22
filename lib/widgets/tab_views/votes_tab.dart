import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voting/vote_controller/vote_controller.dart';
import 'package:voting/widgets/tab_views/confirm_dialog.dart';
import 'package:voting/widgets/tab_views/toasts.dart';

class VotesTab extends StatelessWidget {
  const VotesTab({super.key, required this.controller});
  final VoteController controller;

  @override
  Widget build(BuildContext context) {
    final votes = controller.allVotes.reversed.toList();

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: votes.length,
      itemBuilder: (context, index) {
        final vote = votes[index];
        final isInvalid = vote.isInvalid;

        return Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: BorderDirectional(
              // Directional border
              start: BorderSide(
                color: isInvalid ? Colors.red : Colors.green,
                width: 3,
              ),
            ),

            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 4,
            ),
            title: Text(
              isInvalid ? "صوت باطل" : controller.nameFor(vote.candidateId),
              style: GoogleFonts.ibmPlexSansArabic(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isInvalid ? Colors.red : Colors.deepPurple,
              ),
            ),
            // leading: Text(
            //   "${vote.id}",
            //   style: GoogleFonts.ibmPlexSansArabic(
            //     fontSize: 14,
            //     fontWeight: FontWeight.bold,
            //     color: Colors.black,
            //   ),
            // ),
            trailing:
            // Delete button
            IconButton(
              style: IconButton.styleFrom(padding: EdgeInsets.all(4)),
              onPressed: () {
                ConfirmDialog.show(
                  context,
                  message:
                      isInvalid
                          ? 'هل انت متأكد من حذف صوت باطل ؟'
                          : 'هل انت متأكد من حذف صوت من المرشح "${controller.nameFor(vote.candidateId)}" ؟',
                  confirmText: 'حذف الصوت',
                  onConfirm: () async {
                    // Convert UI index → actual index in Hive
                    final realIndex = votes.length - 1 - index;
                    await controller.deleteVote(realIndex);

                    final toastMessage =
                        isInvalid
                            ? 'تم حذف صوت باطل'
                            : 'تم حذف صوت من المرشح "${controller.nameFor(vote.candidateId)}"';

                    AppToast.error(context, toastMessage);
                  },
                );
              },
              icon: Image.asset(
                "assets/images/delete_vote.png",
                width: 36, // Set appropriate size
                height: 36,
              ),
            ),
          ),
        );
      },
    );
  }
}
