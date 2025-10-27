import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voting/features/voting/presentation/viewmodels/individual_voting_viewmodel.dart';
import 'package:voting/vote_controller/save_event.dart';
import 'package:voting/widgets/tab_views/confirm_dialog.dart';
import 'package:voting/widgets/tab_views/toasts.dart';

/// IndividualEntryTab (MVVM)
/// Multi-select grid for candidates with auto-save when reaching seats.
class IndividualEntryTab extends StatefulWidget {
  const IndividualEntryTab({super.key, required this.vm});

  final IndividualVotingViewModel vm;

  @override
  State<IndividualEntryTab> createState() => _IndividualEntryTabState();
}

class _IndividualEntryTabState extends State<IndividualEntryTab> {
  final Set<String> _selected = <String>{};

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    final isSaving = vm.isSaving;
    final items = vm.candidates;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          // _buildSelectionHeader(),
          // const SizedBox(height: 8),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 0.85, // tweak if needed for balance
              ),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final candidate = items[index];
                final selected = _selected.contains(candidate.id);
                final votes = vm.candidateVoteCounts[candidate.id] ?? 0;
                return AbsorbPointer(
                  absorbing: isSaving,
                  child: Opacity(
                    opacity: isSaving ? 0.6 : 1,
                    child: _SelectableCandidateCard(
                      selected: selected,
                      idLabel: "${candidate.id}#",
                      nickName: candidate.nickName,
                      votes: votes,
                      onTap: () => _onToggle(candidate.id),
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

  Widget _buildSelectionHeader() {
    final vm = widget.vm;
    final max = vm.seats;
    final count = _selected.length;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'عدد المقاعد: $max — تم الاختيار: $count / $max\nسيتم الحفظ تلقائيًا عند اكتمال الاختيار',
              style: GoogleFonts.ibmPlexSansArabic(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: const Color(0xFF374151),
              ),
            ),
          ),
          if (vm.isSaving)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
        ],
      ),
    );
  }

  Future<void> _onToggle(String id) async {
    final vm = widget.vm;
    if (vm.isSaving) return;
    setState(() {
      if (_selected.contains(id)) {
        _selected.remove(id);
      } else {
        _selected.add(id);
      }
    });

    final max = vm.seats;
    if (max > 0 && _selected.length == max) {
      final toSave = List<String>.from(_selected);
      setState(() => _selected.clear());
      await vm.saveCandidateVotes(toSave);
      if (!mounted) return;
      if (vm.saveState == SaveEvent.success) {
        AppToast.success(context, 'تم حفظ بطاقة التصويت');
      } else if (vm.saveState == SaveEvent.failure) {
        setState(() => _selected.addAll(toSave));
        AppToast.error(context, 'فشل الحفظ. حاول مرة أخرى');
      }
    }
  }
}

class _SelectableCandidateCard extends StatelessWidget {
  const _SelectableCandidateCard({
    required this.selected,
    required this.idLabel,
    required this.nickName,
    required this.votes,
    required this.onTap,
  });

  final bool selected;
  final String idLabel;
  final String nickName;
  final int votes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bgColor = selected ? const Color(0xFF2563EB) : Colors.white;
    final textColor = selected ? Colors.white : Colors.black87;
    final subTextColor = selected ? Colors.white70 : Colors.blue[800];

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? const Color(0xFF2563EB) : Colors.grey.shade300,
              width: selected ? 1.5 : 1,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 3,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                idLabel,
                textAlign: TextAlign.center,
                style: GoogleFonts.ibmPlexSansArabic(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                nickName,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.ibmPlexSansArabic(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: subTextColor,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color:
                      selected
                          ? Colors.white.withOpacity(0.15)
                          : const Color(0xFFF3F6FB),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$votes صوت',
                  style: GoogleFonts.ibmPlexSansArabic(
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                    color: selected ? Colors.white : const Color(0xFF374151),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
