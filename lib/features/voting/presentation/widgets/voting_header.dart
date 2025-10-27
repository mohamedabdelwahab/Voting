import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voting/models/district.dart';

/// VotingHeader
/// Gradient header showing district info and an export button.
class VotingHeader extends StatelessWidget {
  const VotingHeader({
    super.key,
    required this.district,
    required this.subtitle,
    required this.onBack,
    required this.onExport,
  });

  final District district;
  final String subtitle;
  final VoidCallback onBack;
  final VoidCallback onExport;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 8, right: 8, left: 16, bottom: 70),
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF245BFB), Color(0xFF9617FA)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            color: Colors.white,
            onPressed: onBack,
          ),
          const SizedBox(width: 4),
          Image.asset(
            "assets/images/${district.icon}.jpg",
            height: 70,
            width: 70,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  district.name,
                  style: GoogleFonts.ibmPlexSansArabic(
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.ibmPlexSansArabic(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: const Color.fromARGB(255, 243, 243, 245),
                  ),
                ),
              ],
            ),
          ),
          InkWell(
            onTap: onExport,
            child: Image.asset(
              "assets/images/export_voting.png",
              height: 44,
              width: 44,
            ),
          ),
        ],
      ),
    );
  }
}
