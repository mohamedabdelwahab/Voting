import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:google_fonts/google_fonts.dart';

class BannerSlider extends StatelessWidget {
  final List<Map<String, String>> sliderData;
  final int currentBanner;
  final Function(int, CarouselPageChangedReason) onBannerChanged;

  const BannerSlider({
    super.key,
    required this.sliderData,
    required this.currentBanner,
    required this.onBannerChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.bottomCenter,
          children: [
            CarouselSlider.builder(
              itemCount: sliderData.length,
              itemBuilder: (context, index, realIndex) {
                return Container(
                  margin: EdgeInsets.symmetric(horizontal: 4),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    image: DecorationImage(
                      image: AssetImage(sliderData[index]["image"]!),
                      fit: BoxFit.cover,
                      colorFilter: ColorFilter.mode(
                        Colors.deepPurple.withOpacity(0.4),
                        BlendMode.overlay,
                      ),
                    ),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(16),

                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          sliderData[index]["title"]!,
                          style: GoogleFonts.ibmPlexSansArabic(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.right,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          sliderData[index]["subtitle"]!,
                          style: GoogleFonts.ibmPlexSansArabic(
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.right,
                        ),
                      ],
                    ),
                  ),
                );
              },
              options: CarouselOptions(
                height: 190,
                autoPlay: true,
                enlargeCenterPage: false,
                viewportFraction: 1.0,
                onPageChanged:
                    (index, reason) => onBannerChanged(index, reason),
              ),
            ),
            Positioned(bottom: 8, child: _buildIndicator()),
          ],
        ),
      ],
    );
  }

  Row _buildIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children:
          sliderData.asMap().entries.map((entry) {
            return GestureDetector(
              onTap:
                  () => onBannerChanged(
                    entry.key,
                    CarouselPageChangedReason.manual,
                  ),
              child: Container(
                width: currentBanner == entry.key ? 16.0 : 8.0,
                height: 8.0,
                margin: const EdgeInsets.symmetric(horizontal: 3.0),
                decoration: BoxDecoration(
                  shape:
                      currentBanner == entry.key
                          ? BoxShape.rectangle
                          : BoxShape.circle,
                  borderRadius:
                      currentBanner == entry.key
                          ? BorderRadius.circular(10)
                          : null,
                  color:
                      currentBanner == entry.key
                          ? Colors.white
                          : Colors.white.withOpacity(0.5),
                ),
              ),
            );
          }).toList(),
    );
  }
}
