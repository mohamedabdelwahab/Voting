import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class StatBox extends StatelessWidget {
  const StatBox({
    super.key,
    required this.title,
    required this.value,
    required this.color,
    required this.decoration,
  });

  final String title;
  final String value;
  final Color color;
  final BoxDecoration decoration;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: decoration,
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: GoogleFonts.ibmPlexSansArabic(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: GoogleFonts.ibmPlexSansArabic(
              color: color,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
