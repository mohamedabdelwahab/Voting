import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voting/vote_controller/individual_vote_controller.dart';
import 'package:voting/widgets/tab_views/confirm_dialog.dart';
import 'package:voting/widgets/tab_views/toasts.dart';
import 'package:voting/vote_controller/save_event.dart';

class IndividualEntryTab extends StatefulWidget {
  const IndividualEntryTab({super.key, required this.controller});
  final IndividualVoteController controller;

  @override
  State<IndividualEntryTab> createState() => _IndividualEntryTabState();
}

class _IndividualEntryTabState extends State<IndividualEntryTab> {
  final Set<String> _selected = <String>{};

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final isSaving = c.isSaving;
    final items = c.candidates;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          _buildSelectionHeader(),
          const SizedBox(height: 8),
          Expanded(
            child: MasonryGridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              itemCount: items.length,
              itemBuilder: (context, index) {
                final candidate = items[index];
                final selected = _selected.contains(candidate.id);
                final votes = c.candidateVoteCounts[candidate.id] ?? 0;
                return AbsorbPointer(
                  absorbing: isSaving,
                  child: Opacity(
                    opacity: isSaving ? 0.6 : 1,
                    child: _SelectableCandidateCard(
                      selected: selected,
                      name: candidate.name,
                      nickName: candidate.nickName,
                      idLabel: "${candidate.id}#",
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
                      await c.addInvalid();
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
    final max = widget.controller.seats;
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
          if (widget.controller.isSaving)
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
    final c = widget.controller;
    if (c.isSaving) return;
    setState(() {
      if (_selected.contains(id)) {
        _selected.remove(id);
      } else {
        _selected.add(id);
      }
    });

    final max = c.seats;
    if (max > 0 && _selected.length == max) {
      final toSave = List<String>.from(_selected);
      setState(() => _selected.clear());
      await c.saveCandidateVotes(toSave);
      if (!mounted) return;
      if (c.saveState == SaveEvent.success) {
        AppToast.success(context, 'تم حفظ بطاقة التصويت');
      } else if (c.saveState == SaveEvent.failure) {
        setState(() => _selected.addAll(toSave));
        AppToast.error(context, 'فشل الحفظ. حاول مرة أخرى');
      }
    }
  }
}

class _SelectableCandidateCard extends StatelessWidget {
  const _SelectableCandidateCard({
    required this.selected,
    required this.name,
    required this.nickName,
    required this.idLabel,
    required this.votes,
    required this.onTap,
  });

  final bool selected;
  final String name;
  final String nickName;
  final String idLabel;
  final int votes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? const Color(0xFF7B5CFF) : Colors.grey.shade300,
              width: selected ? 2 : 1,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 6,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 8),
                child: Row(
                  children: [
                    Text(
                      idLabel,
                      style: GoogleFonts.ibmPlexSansArabic(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const CircleAvatar(
                      radius: 20,
                      backgroundImage: AssetImage('assets/images/man_candidate.png'),
                    ),
                    const Spacer(),
                    Icon(
                      selected ? Icons.check_circle : Icons.radio_button_unchecked,
                      color: selected ? const Color(0xFF7B5CFF) : const Color(0xFF9CA3AF),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: SizedBox(
                  height: 40,
                  child: Text(
                    name,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.ibmPlexSansArabic(
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                      color: Colors.blue[600],
                      height: 1.3,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: SizedBox(
                  height: 50,
                  child: Text(
                    'شهرته: $nickName',
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.ibmPlexSansArabic(
                      fontWeight: FontWeight.w700,
                      fontSize: 17,
                      color: Colors.blue[800],
                      height: 1.3,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F6FB),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$votes صوت',
                  style: GoogleFonts.ibmPlexSansArabic(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: const Color(0xFF374151),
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
