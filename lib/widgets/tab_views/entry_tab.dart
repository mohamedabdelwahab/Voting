import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voting/vote_controller/vote_controller.dart';
import 'package:voting/widgets/candidate_card.dart';
import 'package:voting/widgets/tab_views/confirm_dialog.dart';
import 'package:voting/widgets/tab_views/toasts.dart';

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
                childAspectRatio: 0.599,
                crossAxisSpacing: 0,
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
                        controller.increment(c.id);
                        AppToast.success(
                          context,
                          'تم إضافة صوت للمرشح "${c.name}"',
                        );
                      },
                      onRemove: () {
                        ConfirmDialog.show(
                          context,
                          message:
                              'هل انت متأكد من حذف صوت من المرشح "${c.name}" ؟',
                          confirmText: 'حذف الصوت',
                          onConfirm: () {
                            controller.decrement(c.id);
                            AppToast.error(
                              context,
                              'تم حذف صوت من المرشح "${c.name}"',
                            );
                          },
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
                    onConfirm: () {
                      controller.addInvalid();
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
