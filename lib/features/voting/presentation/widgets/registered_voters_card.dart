import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// RegisteredVotersCard
/// Pill card showing total registered voters with an action button to edit.
class RegisteredVotersCard extends StatelessWidget {
  const RegisteredVotersCard({
    super.key,
    required this.count,
    this.title = "المقيدين في اللجنة الفرعية",
    this.buttonText = "إدخال",
    required this.onTap,
  });

  final int? count;
  final String title;
  final String buttonText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final displayTitle = count != null ? "$title ($count)" : title;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(40),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              displayTitle,
              textAlign: TextAlign.start,
              style: GoogleFonts.ibmPlexSansArabic(
                color: const Color.fromARGB(255, 69, 69, 69),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          InkWell(
            borderRadius: BorderRadius.circular(40),
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 240, 244, 255),
                borderRadius: BorderRadius.circular(40),
              ),
              child: Text(
                buttonText,
                style: GoogleFonts.ibmPlexSansArabic(
                  color: const Color.fromARGB(255, 0, 53, 180),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
