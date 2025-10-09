import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voting/data/app_data.dart';
import 'package:voting/models/government.dart';
import 'package:voting/screens/district_selection_screen.dart';

/// First step: select a Government, then navigate to districts.
class GovernmentSelectionScreen extends StatelessWidget {
  const GovernmentSelectionScreen({super.key, required this.showResult});

  /// Whether we are navigating to results after district selection.
  final bool showResult;

  Future<List<Government>> _loadGovernments() async {
    // In a real app, load from Hive box 'governments'. If empty, fallback to AppData.
    // For now we use bundled data for simplicity.
    return AppData.sampleGovernments;
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text('اختر المحافظة', style: GoogleFonts.ibmPlexSansArabic()),
          backgroundColor: const Color(0xFF245BFB),
          foregroundColor: Colors.white,
        ),
        body: FutureBuilder<List<Government>>(
          future: _loadGovernments(),
          builder: (context, snap) {
            if (!snap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final items = snap.data!;
            if (items.isEmpty) {
              return const Center(child: Text('لا توجد محافظات'));
            }
            return ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final gov = items[i];
                return ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: Color(0xFFE5E7EB)),
                  ),
                  tileColor: Colors.white,
                  title: Text(gov.name, style: GoogleFonts.ibmPlexSansArabic(fontWeight: FontWeight.w600)),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => Directionality(
                          textDirection: TextDirection.rtl,
                          child: DistrictSelectionScreen(
                            showResult: showResult,
                            governmentId: gov.id,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
        backgroundColor: const Color(0xFFF5F6FA),
      ),
    );
  }
}
