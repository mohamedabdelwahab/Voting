import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voting/features/voting/presentation/viewmodels/collection_voting_viewmodel.dart';
import 'package:voting/features/voting/presentation/widgets/collection_card.dart';
import 'package:voting/widgets/tab_views/confirm_dialog.dart';
import 'package:voting/widgets/tab_views/toasts.dart';

/// CollectionEntryTab
/// Grid to add votes for a collection (list). Includes an icon to view members.
class CollectionEntryTab extends StatelessWidget {
  const CollectionEntryTab({super.key, required this.vm});

  final CollectionVotingViewModel vm;

  @override
  Widget build(BuildContext context) {
    final collections = vm.collections;
    final isSaving = vm.isSaving;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          Expanded(
            child: MasonryGridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              itemCount: collections.length,
              itemBuilder: (context, index) {
                final col = collections[index];
                final votes = vm.collectionVoteCounts[col.id] ?? 0;
                return AbsorbPointer(
                  absorbing: isSaving,
                  child: Opacity(
                    opacity: isSaving ? 0.6 : 1,
                    child: CollectionCard(
                      name: col.name,
                      membersCount: col.candidates.length,
                      votes: votes,
                      members: col.candidates,
                      onAdd: () async {
                        await vm.saveCollectionVote(col.id);
                        AppToast.success(
                          context,
                          'تم إضافة صوت للقائمة "${col.name}"',
                        );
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
                    horizontal: 50,
                  ),
                  backgroundColor: const Color.fromARGB(255, 153, 4, 4),
                ),
                onPressed: () {
                  ConfirmDialog.show(
                    context,
                    message: "هل انت متأكد من إبطال الصوت ؟",
                    confirmText: "إبطال صوت",
                    onConfirm: () async {
                      await vm.addInvalid();
                      AppToast.error(context, 'تم إبطال الصوت');
                    },
                  );
                },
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
