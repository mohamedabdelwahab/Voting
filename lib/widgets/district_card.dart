import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voting/widgets/gradient_text.dart';
import '../models/district.dart';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class DistrictCard extends StatelessWidget {
  final District district;
  final bool showResult;

  final VoidCallback? onCounting;
  final VoidCallback? onShowResult;

  const DistrictCard({
    super.key,
    required this.district,
    required this.showResult,
    this.onCounting,
    this.onShowResult,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Background image
          Positioned.fill(
            right: MediaQuery.of(context).size.width * 0.5,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                "assets/images/frame_government.png",
                fit: BoxFit.cover,
              ),
            ),
          ),

          // Main content
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                // Avatar
                Image.asset(
                  "assets/images/${district.icon}.jpg",
                  height: 70,
                  width: 70,
                ),

                const SizedBox(width: 12),

                // Text
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        district.name,
                        style: GoogleFonts.ibmPlexSansArabic(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          foreground:
                              Paint()
                                ..shader = const LinearGradient(
                                  colors: [
                                    Color.fromARGB(255, 150, 23, 250),
                                    Color.fromARGB(255, 36, 91, 251),
                                  ],
                                ).createShader(
                                  const Rect.fromLTWH(0, 0, 200, 70),
                                ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Image.asset(
                            "assets/images/chair.png",
                            height: 16,
                            width: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            "${district.seats} مقاعد",
                            style: GoogleFonts.ibmPlexSansArabic(
                              fontWeight: FontWeight.w500,
                              color: const Color.fromARGB(255, 69, 69, 69),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 12),

                // زرار حسب الحالة
                if (showResult && district.hasVotes)
                  _buildButton("عرض النتيجة", onShowResult)
                else if (!showResult)
                  _buildButton(
                    district.hasVotes ? "استكمال الفرز" : "بدء الفرز",
                    onCounting,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButton(String text, VoidCallback? callback) {
    return InkWell(
      onTap: callback,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color.fromARGB(255, 150, 23, 250),
              Color.fromARGB(255, 36, 91, 251),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              style: GoogleFonts.ibmPlexSansArabic(
                fontWeight: FontWeight.w600,
                color: Colors.white,
                fontSize: 14,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.arrow_forward, color: Colors.white, size: 18),
          ],
        ),
      ),
    );
  }
}
