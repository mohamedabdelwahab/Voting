import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voting/screens/results_screen.dart';
import 'package:voting/screens/individual_voting_screen.dart';
import 'package:voting/screens/collection_voting_screen.dart';
import '../widgets/district_card.dart';
import '../models/district.dart';

class DistrictSelectionScreen extends StatefulWidget {
  const DistrictSelectionScreen({super.key, required this.showResult, this.governmentId});
  final bool showResult;
  final String? governmentId; // optional filter by government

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
    final canCollection = district.isCollectionVoting;
    showModalBottomSheet(
      context: context,
      isScrollControlled: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE5E7EB),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'اختر نوع الفرز',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.ibmPlexSansArabic(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _modeTile(
                    icon: Icons.person,
                    color: Colors.deepPurple,
                    title: 'فرز المرشحين (فردي/متعدد المقاعد)',
                    subtitle: 'اختيار مرشح أو أكثر حسب عدد المقاعد',
                    onTap: () {
                      Navigator.pop(ctx);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => Directionality(
                            textDirection: TextDirection.rtl,
                            child: IndividualVotingScreen(district: district),
                          ),
                        ),
                      );
                    },
                  ),
                  if (canCollection) const SizedBox(height: 8),
                  if (canCollection)
                    _modeTile(
                      icon: Icons.fact_check,
                      color: Colors.teal,
                      title: 'فرز القوائم (قوائم حزبية)',
                      subtitle: 'اختيار قائمة واحدة فقط',
                      onTap: () {
                        Navigator.pop(ctx);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => Directionality(
                              textDirection: TextDirection.rtl,
                              child: CollectionVotingScreen(district: district),
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _modeTile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      tileColor: Colors.white,
      leading: CircleAvatar(backgroundColor: color, child: Icon(icon, color: Colors.white)),
      title: Text(title, style: GoogleFonts.ibmPlexSansArabic(fontWeight: FontWeight.w700)),
      subtitle: Text(subtitle, style: GoogleFonts.ibmPlexSansArabic()),
      onTap: onTap,
    );
  }
}
