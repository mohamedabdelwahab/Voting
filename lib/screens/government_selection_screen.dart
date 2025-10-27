import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voting/data/app_data.dart';
import 'package:voting/models/government.dart';
import 'package:voting/screens/district_selection_screen.dart';
import 'package:voting/features/voting/presentation/widgets/voting_type_sheet.dart';

/// First step: select a Government, then navigate to its districts.
class GovernmentSelectionScreen extends StatefulWidget {
  const GovernmentSelectionScreen({super.key, required this.showResult, this.preselectedType});

  /// Whether we are navigating to results after district selection.
  final bool showResult;
  /// Optional preselected type; when set, DistrictSelectionScreen will skip the type sheet.
  final VotingType? preselectedType;

  @override
  State<GovernmentSelectionScreen> createState() => _GovernmentSelectionScreenState();
}

class _GovernmentSelectionScreenState extends State<GovernmentSelectionScreen> {
  final TextEditingController _searchController = TextEditingController();

  List<Government> allGovernments = [];
  List<Government> filteredGovernments = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadGovernments();
    _searchController.addListener(_filterSearch);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadGovernments() async {
    final items = await Future.value(AppData.sampleGovernments);
    setState(() {
      allGovernments = items;
      filteredGovernments = items;
      isLoading = false;
    });
  }

  void _filterSearch() {
    final q = _searchController.text.trim();
    setState(() {
      filteredGovernments = q.isEmpty
          ? allGovernments
          : allGovernments.where((g) => g.name.contains(q)).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F6FA),
        body: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: filteredGovernments.length,
                      itemBuilder: (context, index) {
                        final gov = filteredGovernments[index];
                        return _GovernmentCard(
                          governmentName: gov.name,
                          districtsCount: gov.districts.length,
                          icon: gov.districts.isNotEmpty ? gov.districts.first.icon : null,
                          onOpenDistricts: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => Directionality(
                                  textDirection: TextDirection.rtl,
                                  child: DistrictSelectionScreen(
                                    showResult: widget.showResult,
                                    governmentId: gov.id,
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.only(top: 40, right: 10, left: 10, bottom: 20),
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF245BFB), Color(0xFF9617FA)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back),
                color: Colors.white,
                onPressed: () => Navigator.pop(context),
              ),
              Text(
                "اختر المحافظة",
                style: GoogleFonts.ibmPlexSansArabic(
                  color: const Color.fromARGB(255, 243, 243, 245),
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(flex: 2),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color.fromARGB(255, 163, 69, 251),
                  Color.fromARGB(255, 80, 118, 252),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: TextField(
              controller: _searchController,
              textAlign: TextAlign.right,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "ابحث عن المحافظة",
                hintStyle: GoogleFonts.ibmPlexSansArabic(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: const Color.fromARGB(255, 243, 243, 245),
                ),
                prefixIcon: const Icon(Icons.search, color: Colors.white),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GovernmentCard extends StatelessWidget {
  const _GovernmentCard({
    required this.governmentName,
    required this.districtsCount,
    required this.onOpenDistricts,
    this.icon,
  });

  final String governmentName;
  final int districtsCount;
  final VoidCallback onOpenDistricts;
  final String? icon;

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
          // Background texture similar to DistrictCard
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
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                // Thumbnail (use first district icon if available)
                if (icon != null)
                  Image.asset(
                    "assets/images/${icon}.jpg",
                    height: 70,
                    width: 70,
                  )
                else
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: const Color(0xFFEFF3FF),
                    child: const Icon(Icons.location_city, color: Color(0xFF245BFB), size: 28),
                  ),
                const SizedBox(width: 12),
                // Texts
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        governmentName,
                        style: GoogleFonts.ibmPlexSansArabic(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          foreground: Paint()
                            ..shader = const LinearGradient(
                              colors: [
                                Color.fromARGB(255, 150, 23, 250),
                                Color.fromARGB(255, 36, 91, 251),
                              ],
                            ).createShader(const Rect.fromLTWH(0, 0, 200, 70)),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.map, size: 16, color: Color.fromARGB(255, 69, 69, 69)),
                          const SizedBox(width: 4),
                          Text(
                            "$districtsCount دوائر",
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
                _buildButton("عرض الدوائر", onOpenDistricts),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButton(String text, VoidCallback callback) {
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
