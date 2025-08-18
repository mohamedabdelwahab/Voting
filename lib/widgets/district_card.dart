import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voting/widgets/gradient_text.dart';
import '../models/district.dart';

class DistrictCard extends StatelessWidget {
  final District district;
  final VoidCallback onSelect;

  const DistrictCard({
    super.key,
    required this.district,
    required this.onSelect,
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
          // Background image from middle to end
          Positioned.fill(
            right:
                MediaQuery.of(context).size.width * 0.5, // Start at 30% width
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),

              child: Image.asset(
                "assets/images/frame_government.png", // Your background image
                fit: BoxFit.cover,
                // Adjust opacity
              ),
            ),
          ),

          // Main content
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                // Avatar on the left
                CircleAvatar(
                  radius: 26,
                  backgroundColor: district.color.withOpacity(0.2),
                  child: Icon(district.icon, color: district.color, size: 30),
                ),
                const SizedBox(width: 12),

                // Text in the middle
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GradientText(
                        gradient: LinearGradient(
                          colors: [
                            const Color.fromARGB(255, 150, 23, 250),
                            const Color.fromARGB(255, 36, 91, 251),
                          ],
                        ),
                        text: district.name,
                        style: GoogleFonts.ibmPlexSansArabic(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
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

                // Button on the right
                InkWell(
                  onTap: onSelect,
                  borderRadius: BorderRadius.circular(30),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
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
                          "اختر",
                          style: GoogleFonts.ibmPlexSansArabic(
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.arrow_forward,
                          color: Colors.white,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
