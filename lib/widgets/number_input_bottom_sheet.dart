import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class NumberInputBottomSheet extends StatefulWidget {
  final String title;
  final String hintText;
  final int? initialValue;
  final Future<void> Function(int? newValue) onSave;

  const NumberInputBottomSheet({
    super.key,
    required this.title,
    required this.hintText,
    required this.initialValue,
    required this.onSave,
  });

  @override
  State<NumberInputBottomSheet> createState() => _NumberInputBottomSheetState();
}

class _NumberInputBottomSheetState extends State<NumberInputBottomSheet> {
  late TextEditingController textController;

  @override
  void initState() {
    super.initState();
    textController = TextEditingController(
      text: widget.initialValue?.toString() ?? '',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(
                top: 32,
                bottom: 61,
                left: 16,
                right: 16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.title,
                    style: GoogleFonts.ibmPlexSansArabic(
                      fontSize: 14,
                      color: const Color.fromARGB(255, 69, 69, 69),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // TextField
                  TextField(
                    controller: textController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: widget.hintText,
                      filled: true,
                      hintStyle: GoogleFonts.ibmPlexSansArabic(
                        color: const Color.fromARGB(255, 26, 26, 26),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: Colors.grey),
                      ),
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: Colors.grey),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: Color.fromARGB(255, 201, 201, 201),
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 14,
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Save Button
                  InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () async {
                      final newValue =
                          int.tryParse(textController.text) ??
                          widget.initialValue;
                      await widget.onSave(newValue);
                      if (context.mounted) Navigator.pop(context);
                    },
                    child: Container(
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 36,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color.fromARGB(255, 163, 69, 251),
                            Color.fromARGB(255, 80, 118, 252),
                          ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        "حفظ",
                        style: GoogleFonts.ibmPlexSansArabic(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ), // end Container
                  ), // end InkWell
                ], // end children
              ), // end Column
            ), // end SingleChildScrollView
          ), // end SafeArea
        ), // end Padding
      ), // end GestureDetector
    ); // end Directionality
  }
}

/// Reusable helper to present the number input bottom sheet.
///
/// Usage:
///   // Example
///     context: context,
///     title: '...',
///     hint: '...',
///     initialValue: 0,
///     onSave: (value) async { ... },
///   );
void showNumberInputSheet({
  required BuildContext context,
  required String title,
  required String hint,
  required int? initialValue,
  required Future<void> Function(int?) onSave,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (_) {
      return NumberInputBottomSheet(
        title: title,
        hintText: hint,
        initialValue: initialValue,
        onSave: onSave,
      );
    },
  );
}
