import 'package:intl/intl.dart';

import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;

import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';

import 'package:intl/intl.dart';

import 'dart:io';
import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

Future<void> exportVotesPdf({
  required int? totalVoters,
  required int votersVoted,
  required int invalidVotes,
  required int validVotes,
  required List<Map<String, dynamic>> candidates,
}) async {
  final pdf = pw.Document();

  // Load fonts
  final fontData = await rootBundle.load(
    "assets/fonts/IBMPlexSansArabic-Regular.ttf",
  );
  final arabicFont = pw.Font.ttf(fontData.buffer.asByteData());

  final fontBoldData = await rootBundle.load(
    "assets/fonts/IBMPlexSansArabic-Bold.ttf",
  );
  final arabicFontBold = pw.Font.ttf(fontBoldData.buffer.asByteData());

  pdf.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(30),
      theme: pw.ThemeData.withFont(base: arabicFont),
      build:
          (context) => [
            // Header Data
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                _buildPdfHeaderLine(
                  "إجمالي عدد الناخبين المقيدين أمام اللجنة الفرعية: ",
                  totalVoters?.toString() ?? '',
                  arabicFont,
                  arabicFontBold,
                ),
                _buildPdfHeaderLine(
                  "إجمالي عدد الناخبين الذين أدلوا بأصواتهم: ",
                  votersVoted.toString(),
                  arabicFont,
                  arabicFontBold,
                ),
                _buildPdfHeaderLine(
                  "إجمالي الأصوات الباطلة: ",
                  invalidVotes.toString(),
                  arabicFont,
                  arabicFontBold,
                ),
                _buildPdfHeaderLine(
                  "إجمالي عدد الأصوات الصحيحة: ",
                  validVotes.toString(),
                  arabicFont,
                  arabicFontBold,
                ),
                pw.SizedBox(height: 20),

                // Candidates Title
                pw.Text(
                  "إجمالي عدد الأصوات التي حصل عليها كل مترشح:",
                  style: pw.TextStyle(
                    font: arabicFont,
                    fontSize: 17, // was 13 originally → now +4
                    fontWeight: pw.FontWeight.normal,
                  ),
                  textAlign: pw.TextAlign.center,
                  textDirection: pw.TextDirection.rtl,
                ),
              ],
            ),
            pw.SizedBox(height: 15),

            // Candidates Table with RTL direction
            _buildPdfTable(candidates, arabicFont, arabicFontBold),
          ],
    ),
  );

  // Generate unique filename with timestamp
  final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
  final dir = await getApplicationDocumentsDirectory();
  final file = File("${dir.path}/election_results_$timestamp.pdf");

  await file.writeAsBytes(await pdf.save());
  await OpenFilex.open(file.path);
}

// ----------------- Helper functions -----------------

// Header line
pw.Widget _buildPdfHeaderLine(
  String label,
  String value,
  pw.Font regularFont,
  pw.Font boldFont,
) {
  return pw.RichText(
    textDirection: pw.TextDirection.rtl,
    text: pw.TextSpan(
      children: [
        pw.TextSpan(
          text: label,
          style: pw.TextStyle(
            font: regularFont,
            fontSize: 20, // was 16 originally → now +4
            color: PdfColors.grey700,
          ),
        ),
        pw.TextSpan(
          text: value,
          style: pw.TextStyle(
            font: boldFont,
            fontSize: 21, // was 17 originally → now +4
            color: PdfColors.grey700,
          ),
        ),
        pw.TextSpan(
          text: " ناخباً ",
          style: pw.TextStyle(
            font: regularFont,
            fontSize: 20, // was 16 originally → now +4
            color: PdfColors.grey700,
          ),
        ),
      ],
    ),
  );
}

// Candidates table
pw.Widget _buildPdfTable(
  List<Map<String, dynamic>> candidates,
  pw.Font regularFont,
  pw.Font boldFont,
) {
  return pw.Container(
    decoration: pw.BoxDecoration(
      border: pw.Border.all(color: PdfColors.grey300, width: 1),
      borderRadius: const pw.BorderRadius.all(pw.Radius.circular(12)),
    ),
    child: pw.Table(
      border: pw.TableBorder.symmetric(
        inside: pw.BorderSide(color: PdfColors.grey300, width: 1),
      ),
      columnWidths: {
        0: const pw.FixedColumnWidth(80),
        1: const pw.FlexColumnWidth(),
        2: const pw.FixedColumnWidth(40),
      },
      children: [
        // Table header
        pw.TableRow(
          decoration: const pw.BoxDecoration(
            color: PdfColor.fromInt(0xFFDAE3FE),
          ),
          children: [
            pw.Padding(
              padding: const pw.EdgeInsets.all(8),
              child: pw.Text(
                'الأصوات بالأرقام',
                style: pw.TextStyle(
                  font: boldFont,
                  fontSize: 19,
                ), // was 15 → +4
                textAlign: pw.TextAlign.center,
                textDirection: pw.TextDirection.rtl,
              ),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(8),
              child: pw.Text(
                'اسم المرشح وشهرته',
                style: pw.TextStyle(
                  font: boldFont,
                  fontSize: 19,
                ), // was 15 → +4
                textAlign: pw.TextAlign.center,
                textDirection: pw.TextDirection.rtl,
              ),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(8),
              child: pw.Text(
                'م',
                style: pw.TextStyle(
                  font: boldFont,
                  fontSize: 19,
                ), // was 15 → +4
                textAlign: pw.TextAlign.center,
                textDirection: pw.TextDirection.rtl,
              ),
            ),
          ],
        ),
        // Candidate rows
        ...candidates.asMap().entries.map((entry) {
          final index = entry.key;
          final candidate = entry.value;
          return pw.TableRow(
            children: [
              // Votes
              pw.Padding(
                padding: const pw.EdgeInsets.all(8),
                child: pw.Text(
                  candidate['votes'].toString(),
                  style: pw.TextStyle(
                    font: regularFont,
                    fontSize: 19,
                  ), // was 15 → +4
                  textAlign: pw.TextAlign.center,
                ),
              ),
              // Candidate
              pw.Padding(
                padding: const pw.EdgeInsets.all(8),
                child: _buildCandidateCell(candidate, regularFont),
              ),
              // Serial
              pw.Padding(
                padding: const pw.EdgeInsets.all(8),
                child: pw.Text(
                  '${index + 1}',
                  style: pw.TextStyle(
                    font: boldFont,
                    fontSize: 19,
                  ), // was 15 → +4
                  textAlign: pw.TextAlign.center,
                ),
              ),
            ],
          );
        }).toList(),
      ],
    ),
  );
}

// Candidate cell (with nickname)
pw.Widget _buildCandidateCell(
  Map<String, dynamic> candidate,
  pw.Font regularFont,
) {
  final hasNickname =
      candidate.containsKey('nickname') &&
      candidate['nickname'] != null &&
      candidate['nickname'].toString().isNotEmpty;

  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.end,
    children: [
      pw.Text(
        candidate['name'] ?? '',
        style: pw.TextStyle(font: regularFont, fontSize: 19), // was 15 → +4
        textDirection: pw.TextDirection.rtl,
        textAlign: pw.TextAlign.right,
      ),
      if (hasNickname)
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.end,
          children: [
            pw.Text(
              candidate['nickname'].toString(),
              style: pw.TextStyle(
                font: regularFont,
                fontSize: 18, // was 14 → +4
                color: PdfColor.fromInt(0xFF245BFB),
                fontWeight: pw.FontWeight.bold,
              ),
              textDirection: pw.TextDirection.rtl,
              textAlign: pw.TextAlign.right,
            ),
            pw.SizedBox(width: 4),
            pw.Text(
              'وشهرته:',
              style: pw.TextStyle(
                font: regularFont,
                fontSize: 19,
              ), // was 15 → +4
              textDirection: pw.TextDirection.rtl,
              textAlign: pw.TextAlign.right,
            ),
          ],
        ),
    ],
  );
}
