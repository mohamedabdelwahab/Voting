import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voting/widgets/gradient_text.dart';

class ElectionResultsWidget extends StatelessWidget {
  final int totalVoters;
  final int votersVoted;
  final int invalidVotes;
  final int validVotes;
  final List<Map<String, dynamic>> candidates;

  const ElectionResultsWidget({
    super.key,
    required this.totalVoters,
    required this.votersVoted,
    required this.invalidVotes,
    required this.validVotes,
    required this.candidates,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        padding: const EdgeInsets.all(24),
        color: Colors.white,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header data
            _buildHeaderData(),
            const SizedBox(height: 20),

            // Candidates title
            Text(
              textAlign: TextAlign.center,
              "إجمالي عدد الأصوات التي حصل عليها كل مترشح:",
              style: GoogleFonts.ibmPlexSansArabic(
                fontSize: 11,
                fontWeight: FontWeight.w400,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 15),

            // Candidates table
            _buildCandidatesTable(),
            const SizedBox(height: 40),

            // Footer with date and signatures
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderData() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeaderLine(
          "إجمالي عدد الناخبين المقيدين أمام اللجنة الفرعية: ",
          "$totalVoters",
        ),
        _buildHeaderLine(
          "إجمالي عدد الناخبين الذين أدلوا بأصواتهم: ",
          "$votersVoted",
        ),
        _buildHeaderLine("إجمالي الأصوات الباطلة: ", "$invalidVotes"),
        _buildHeaderLine("إجمالي عدد الأصوات الصحيحة: ", "$validVotes"),
      ],
    );
  }

  Widget _buildHeaderLine(String label, String number) {
    return RichText(
      textDirection: TextDirection.rtl,
      text: TextSpan(
        style: const TextStyle(fontSize: 14, height: 1.8, color: Colors.black),
        children: [
          TextSpan(
            text: label,
            style: GoogleFonts.ibmPlexSansArabic(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: const Color.fromARGB(255, 69, 69, 69),
            ),
          ),
          TextSpan(
            text: number,
            style: GoogleFonts.ibmPlexSansArabic(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: const Color.fromARGB(255, 69, 69, 69),
            ),
          ),
          TextSpan(
            text: "  ناخباً  ",
            style: GoogleFonts.ibmPlexSansArabic(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: const Color.fromARGB(255, 69, 69, 69),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCandidatesTable() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: const Color.fromARGB(255, 207, 207, 207),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12), // يخلي الخلفية والحدود دائرية
        child: Table(
          border: TableBorder.symmetric(
            inside: BorderSide(
              color: const Color.fromARGB(255, 207, 207, 207),
              width: 1,
            ),
          ),
          columnWidths: const {
            0: FixedColumnWidth(40),
            1: FlexColumnWidth(),
            2: FixedColumnWidth(80),
          },
          children: [
            // Table header (يأخذ نفس الradius فوق)
            TableRow(
              decoration: const BoxDecoration(
                color: Color.fromARGB(255, 218, 227, 254),
              ),
              children: [
                _buildCell("م", align: TextAlign.center, isHeader: true),

                _buildCell(
                  "اسم المرشح وشهرته",
                  align: TextAlign.center,
                  isHeader: true,
                ),
                _buildCell(
                  "الأصوات بالأرقام",
                  align: TextAlign.center,
                  isHeader: true,
                ),
              ],
            ),

            // Candidate rows
            ...candidates.asMap().entries.map((entry) {
              final index = entry.key;
              final candidate = entry.value;
              return TableRow(
                children: [
                  _buildCell(
                    "${index + 1}",
                    align: TextAlign.center,
                    isHeader: true,
                  ),

                  _buildCell(
                    candidate["name"],
                    align: TextAlign.start,
                    nickname: candidate["nickname"], // <-- دايمًا موجود
                  ),
                  _buildCell(
                    candidate["votes"].toString(),
                    align: TextAlign.center,
                  ),
                ],
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildCell(
    String text, {
    TextAlign align = TextAlign.left,
    bool isHeader = false,
    String? nickname,
  }) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child:
          isHeader
              ? Text(
                text,
                textAlign: align,
                style: GoogleFonts.ibmPlexSansArabic(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              )
              : _buildCandidateColumn(text, nickname, align),
    );
  }

  /// يبني نص المرشح كـ عمود (الاسم في سطر، الشهرة في سطر)
  Widget _buildCandidateColumn(String name, String? nickname, TextAlign align) {
    if (nickname == null || nickname.isEmpty) {
      return Text(
        name,
        textAlign: align,
        style: GoogleFonts.ibmPlexSansArabic(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: Colors.black,
        ),
      );
    }

    return Column(
      crossAxisAlignment:
          align == TextAlign.right
              ? CrossAxisAlignment.end
              : align == TextAlign.center
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.start,
      children: [
        Text(
          name,
          textAlign: align,
          style: GoogleFonts.ibmPlexSansArabic(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "وشهرته: ",
              style: GoogleFonts.ibmPlexSansArabic(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
            GradientText(
              text: nickname,
              gradient: LinearGradient(
                colors: [
                  const Color.fromARGB(255, 150, 23, 250),
                  const Color.fromARGB(255, 36, 91, 251),
                ],
              ),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ],
    );
  }
}
