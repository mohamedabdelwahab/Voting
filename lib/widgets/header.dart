import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voting/widgets/gradient_text.dart';

class Header extends StatelessWidget {
  const Header({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Image.asset("assets/images/home_voting.png", height: 69),
        const SizedBox(height: 15),
        GradientText(
          gradient: LinearGradient(
            colors: [
              const Color.fromARGB(255, 150, 23, 250),
              const Color.fromARGB(255, 36, 91, 251),
            ],
          ),
          text: "فرز الأصوات",
          style: GoogleFonts.ibmPlexSansArabic(
            color: Colors.blue[700],
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          "نظام فرز متطور لانتخابات مجلس الشيوخ المصري",
          style: GoogleFonts.ibmPlexSansArabic(
            fontWeight: FontWeight.w500,
            color: const Color.fromARGB(255, 122, 122, 122),
            fontSize: 14,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
