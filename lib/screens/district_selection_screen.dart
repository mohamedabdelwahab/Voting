import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voting/screens/results_screen.dart';
import 'package:voting/features/voting/presentation/widgets/voting_type_sheet.dart';
import 'package:voting/features/voting/presentation/screens/collection_voting_screen.dart';
import 'package:voting/features/voting/presentation/screens/individual_voting_screen.dart';
import '../widgets/district_card.dart';
import '../models/district.dart';

class DistrictSelectionScreen extends StatefulWidget {
  const DistrictSelectionScreen({super.key, required this.showResult, this.governmentId, this.preselectedType});
  final bool showResult;
  final String? governmentId; // optional filter by government
  final VotingType? preselectedType; // optional: skip sheet and navigate directly

  @override
  State<DistrictSelectionScreen> createState() =>
      _DistrictSelectionScreenState();
}

class _DistrictSelectionScreenState extends State<DistrictSelectionScreen> {
  final TextEditingController _searchController = TextEditingController();

  List<District> allDistricts = [];
  List<District> filteredDistricts = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDistricts();
    _searchController.addListener(_filterSearch);
  }

  Future<void> _loadDistricts() async {
    final districts = await District.loadAllDistricts(); // ← Future
    final filtered = widget.governmentId == null
        ? districts
        : districts.where((d) => d.governmentId == widget.governmentId).toList();
    setState(() {
      allDistricts = filtered;
      filteredDistricts = filtered;
      isLoading = false;
    });
  }

  void _filterSearch() {
    final query = _searchController.text.trim();
    setState(() {
      filteredDistricts =
          query.isEmpty
              ? allDistricts
              : allDistricts.where((d) => d.name.contains(query)).toList();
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
              child:
                  isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: filteredDistricts.length,
                        itemBuilder: (context, index) {
                          final district = filteredDistricts[index];
                          return DistrictCard(
                            showResult: widget.showResult,
                            district: district,
                            onShowResult: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (_) => Directionality(
                                        textDirection: TextDirection.rtl,
                                        child: ResultsScreen(
                                          district: district,
                                        ),
                                      ),
                                ),
                              );
                            },
                            onCounting: () {
                              _showVotingTypeSheet(context, district);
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
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
              Text(
                "اختر الدائرة",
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
                hintText: "ابحث عن الدائرة",
                hintStyle: GoogleFonts.ibmPlexSansArabic(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color.fromARGB(255, 243, 243, 245),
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

  void _showVotingTypeSheet(BuildContext context, District district) {
    // If a type was preselected (e.g., from home), navigate directly.
    if (widget.preselectedType != null) {
      if (widget.preselectedType == VotingType.collection) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const Directionality(
              textDirection: TextDirection.rtl,
              child: CollectionVotingScreen(),
            ),
          ),
        );
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => Directionality(
              textDirection: TextDirection.rtl,
              child: IndividualVotingScreen(district: district),
            ),
          ),
        );
      }
      return;
    }

    // Otherwise, default to Individual voting directly.
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Directionality(
          textDirection: TextDirection.rtl,
          child: IndividualVotingScreen(district: district),
        ),
      ),
    );
  }
}
