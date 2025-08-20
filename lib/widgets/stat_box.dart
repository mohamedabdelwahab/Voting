import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class StatBox extends StatelessWidget {
  const StatBox({
    super.key,
    required this.title,
    required this.value,
    required this.color,
    required this.decoration,
    this.icon, // Optional icon parameter
  });

  final String title;
  final String value;
  final Color color;
  final BoxDecoration decoration;
  final Widget? icon; // Added icon property

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: decoration,
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // The main content of the StatBox
          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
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
          // Overlay the icon if provided
          if (icon != null)
            Positioned(
              top: -14, // Adjust the position as needed
              right: 4, // Adjust the position as needed
              child: icon!,
            ),
        ],
      ),
    );
  }
}
