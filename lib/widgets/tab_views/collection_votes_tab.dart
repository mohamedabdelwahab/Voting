import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voting/vote_controller/collection_vote_controller.dart';
import 'package:voting/models/collection_vote.dart';
import 'package:voting/widgets/tab_views/confirm_dialog.dart';
import 'package:voting/widgets/tab_views/toasts.dart';

class CollectionVotesTab extends StatelessWidget {
  const CollectionVotesTab({super.key, required this.controller});
  final CollectionVoteController controller;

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
            trailing: IconButton(
              style: IconButton.styleFrom(padding: const EdgeInsets.all(4)),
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
                    AppToast.error(
                      context,
                      isInvalid ? 'تم حذف صوت باطل' : 'تم حذف التصويت',
                    );
                  },
                );
              },
              icon: Image.asset(
                'assets/images/delete_vote.png',
                width: 36,
                height: 36,
              ),
            ),
          ),
        );
      },
    );
  }
}

String _titleForVote(CollectionVoteController controller, CollectionVote vote) {
  if (vote.isInvalid) return 'صوت باطل';
  final id = vote.collectionId;
  final name = controller.nameFor(id);
  return 'قائمة: $name';
}
