import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voting/vote_controller/vote_controller.dart';
import 'package:voting/models/vote_models.dart';
import 'package:voting/widgets/tab_views/confirm_dialog.dart';
import 'package:voting/widgets/tab_views/toasts.dart';

class VotesTab extends StatelessWidget {
  const VotesTab({super.key, required this.controller});
  final VoteController controller;

  @override
  Widget build(BuildContext context) {
    final votes = controller.allVotes.reversed.toList();

    // Render a reverse-chronological list of ballots with safe handling
    // for legacy single-candidate votes, multi-seat selections, and
    // collection-based votes.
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
              _titleForVote(controller, vote),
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
                  message: isInvalid
                      ? 'هل انت متأكد من حذف صوت باطل ؟'
                      : 'هل انت متأكد من حذف هذا التصويت؟',
                  confirmText: 'حذف الصوت',
                  onConfirm: () async {
                    // Convert UI index → actual index in Hive
                    final realIndex = votes.length - 1 - index;
                    await controller.deleteVote(realIndex);

                    final toastMessage = isInvalid
                        ? 'تم حذف صوت باطل'
                        : 'تم حذف التصويت';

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

/// Build a user-friendly title for a given [Vote] considering legacy,
/// multi-seat, and collection-based ballots.
String _titleForVote(VoteController controller, Vote vote) {
  if (vote.isInvalid) return 'صوت باطل';

  // Multi-seat ballot: join candidate names
  final multi = vote.selectedCandidateIds;
  if (multi != null && multi.isNotEmpty) {
    final names = multi.map((id) => controller.nameFor(id)).join(' + ');
    return 'تصويت متعدد: $names';
  }

  // Collection-based ballot: show collection id (or resolve name elsewhere)
  final col = vote.collectionId;
  if (col != null && col.isNotEmpty) {
    return 'قائمة: $col';
  }

  // Legacy single-candidate ballot
  final id = vote.candidateId ?? '';
  return id.isEmpty ? 'صوت' : controller.nameFor(id);
}
}
