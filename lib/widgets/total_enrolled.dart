import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CommitteeInfoCard extends StatelessWidget {
  final String title;
  final int? count; // اختياري: يظهر لو مش null
  final String buttonText;
  final VoidCallback onButtonTap;

  const CommitteeInfoCard({
    super.key,
    required this.title,
    this.count,
    this.buttonText = "إدخال",
    required this.onButtonTap,
  });

  @override
  Widget build(BuildContext context) {
    // لو فيه count ضيفه بين أقواس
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
            onTap: onButtonTap,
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
