import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voting/features/voting/presentation/viewmodels/individual_voting_viewmodel.dart';
import 'package:voting/widgets/tab_views/confirm_dialog.dart';
import 'package:voting/widgets/tab_views/toasts.dart';

/// IndividualVotesTab (MVVM)
/// Shows recorded ballots and allows deleting.
class IndividualVotesTab extends StatelessWidget {
  const IndividualVotesTab({super.key, required this.vm});
  final IndividualVotingViewModel vm;

  @override
  Widget build(BuildContext context) {
    final votes = vm.allVotes.reversed.toList();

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
              _titleForVote(vm, vote.candidateIds, isInvalid),
              style: GoogleFonts.ibmPlexSansArabic(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isInvalid ? Colors.red : Colors.deepPurple,
              ),
            ),
            trailing: IconButton(
              padding: const EdgeInsets.all(4),
              iconSize: 28,
              onPressed: () {
                ConfirmDialog.show(
                  context,
                  message: isInvalid
                      ? 'هل انت متأكد من حذف صوت باطل ؟'
                      : 'هل انت متأكد من حذف هذا التصويت؟',
                  confirmText: 'حذف الصوت',
                  onConfirm: () async {
                    final realIndex = votes.length - 1 - index;
                    await vm.deleteVote(realIndex);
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

String _titleForVote(
  IndividualVotingViewModel vm,
  List<String> candidateIds,
  bool isInvalid,
) {
  if (isInvalid) return 'صوت باطل';
  if (candidateIds.isNotEmpty) {
    final names = candidateIds.map((id) => vm.nameFor(id)).join(' + ');
    if (candidateIds.length == 1) return names;
    return 'تصويت متعدد: $names';
  }
  return 'صوت';
}
