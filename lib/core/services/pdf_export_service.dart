import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../features/cases/data/case_model.dart';
import '../utils/date_utils.dart';

/// Exports a polished, Arabic RTL PDF summary for a single Case.
class PdfExportService {
  PdfExportService._();
  static final PdfExportService instance = PdfExportService._();

  Future<Uint8List> buildCaseSummaryPdf(LegalCase legalCase) async {
    final regularData = await rootBundle.load('assets/fonts/Cairo-Regular.ttf');
    final boldData = await rootBundle.load('assets/fonts/Cairo-Bold.ttf');
    final regularFont = pw.Font.ttf(regularData);
    final boldFont = pw.Font.ttf(boldData);

    final navy = PdfColor.fromHex('#1E293B');
    final gold = PdfColor.fromHex('#D97706');
    final slateBg = PdfColor.fromHex('#F8FAFC');
    final border = PdfColor.fromHex('#CBD5E1');
    final muted = PdfColor.fromHex('#64748B');

    final doc = pw.Document(
      title: 'ملخص القضية ${legalCase.caseNumber}',
      author: 'تطبيق ميزان',
    );

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        textDirection: pw.TextDirection.rtl,
        theme: pw.ThemeData.withFont(
          base: regularFont,
          bold: boldFont,
        ),
        header: (context) => pw.Container(
          margin: const pw.EdgeInsets.only(bottom: 18),
          padding: const pw.EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: pw.BoxDecoration(
            color: navy,
            borderRadius: const pw.BorderRadius.all(pw.Radius.circular(10)),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'ملخص ملف قضائي',
                    style: pw.TextStyle(
                      font: boldFont,
                      fontSize: 18,
                      color: PdfColors.white,
                    ),
                  ),
                  pw.SizedBox(height: 2),
                  pw.Text(
                    'تطبيق ميزان - المنظم القانوني الشخصي',
                    style: pw.TextStyle(
                      font: regularFont,
                      fontSize: 10,
                      color: PdfColor.fromHex('#CBD5E1'),
                    ),
                  ),
                ],
              ),
              pw.Container(
                padding:
                    const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: pw.BoxDecoration(
                  color: gold,
                  borderRadius:
                      const pw.BorderRadius.all(pw.Radius.circular(6)),
                ),
                child: pw.Text(
                  legalCase.status,
                  style: pw.TextStyle(
                    font: boldFont,
                    fontSize: 11,
                    color: PdfColors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        footer: (context) => pw.Container(
          margin: const pw.EdgeInsets.only(top: 12),
          padding: const pw.EdgeInsets.only(top: 8),
          decoration: pw.BoxDecoration(
            border: pw.Border(top: pw.BorderSide(color: border, width: 0.7)),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'تاريخ التصدير: ${LegalDateUtils.formatShortDate(DateTime.now())}',
                style: pw.TextStyle(fontSize: 9, color: muted),
              ),
              pw.Text(
                'صفحة ${context.pageNumber} من ${context.pagesCount}',
                style: pw.TextStyle(fontSize: 9, color: muted),
              ),
            ],
          ),
        ),
        build: (context) => [
          _sectionTitle('البيانات الأساسية', navy, gold, boldFont),
          pw.SizedBox(height: 8),
          pw.Container(
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              color: slateBg,
              border: pw.Border.all(color: border, width: 0.8),
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
            ),
            child: pw.Column(
              children: [
                _infoRow('رقم القضية:', legalCase.caseNumber, boldFont),
                _infoRow('الموكل / الأطراف:', legalCase.clientParties, boldFont),
                _infoRow('المحكمة المختصة:', legalCase.court, boldFont),
                _infoRow('نوع القضية:', legalCase.caseType, boldFont),
                _infoRow(
                  'موعد الجلسة القادمة:',
                  LegalDateUtils.formatShortDate(legalCase.nextHearingDate),
                  boldFont,
                ),
                if (legalCase.folder != null && legalCase.folder!.isNotEmpty)
                  _infoRow('المجلد:', legalCase.folder!, boldFont),
              ],
            ),
          ),
          if (legalCase.tags.isNotEmpty) ...[
            pw.SizedBox(height: 18),
            _sectionTitle('الوسوم', navy, gold, boldFont),
            pw.SizedBox(height: 8),
            pw.Wrap(
              spacing: 6,
              runSpacing: 6,
              children: legalCase.tags
                  .map(
                    (tag) => pw.Container(
                      padding: const pw.EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: pw.BoxDecoration(
                        color: PdfColor.fromHex('#FEF3C7'),
                        border: pw.Border.all(color: gold, width: 0.6),
                        borderRadius:
                            const pw.BorderRadius.all(pw.Radius.circular(6)),
                      ),
                      child: pw.Text(
                        '#$tag',
                        style: pw.TextStyle(
                          font: boldFont,
                          fontSize: 10,
                          color: PdfColor.fromHex('#92400E'),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
          pw.SizedBox(height: 18),
          _sectionTitle('الملاحظات والإجراءات', navy, gold, boldFont),
          pw.SizedBox(height: 8),
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: border, width: 0.8),
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
            ),
            child: pw.Text(
              legalCase.notes.trim().isEmpty
                  ? 'لا توجد ملاحظات مسجلة لهذه القضية.'
                  : legalCase.notes,
              style: const pw.TextStyle(fontSize: 11.5, lineSpacing: 5),
            ),
          ),
          if (legalCase.attachments.isNotEmpty) ...[
            pw.SizedBox(height: 18),
            _sectionTitle(
              'المرفقات المسجلة (${legalCase.attachments.length})',
              navy,
              gold,
              boldFont,
            ),
            pw.SizedBox(height: 8),
            ...legalCase.attachments.map(
              (att) => pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 6),
                padding:
                    const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: pw.BoxDecoration(
                  color: slateBg,
                  border: pw.Border.all(color: border, width: 0.6),
                  borderRadius:
                      const pw.BorderRadius.all(pw.Radius.circular(6)),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Expanded(
                      child: pw.Text(
                        att.fileName,
                        style: const pw.TextStyle(fontSize: 10.5),
                      ),
                    ),
                    pw.Text(
                      att.isPdf ? 'PDF' : 'صورة',
                      style: pw.TextStyle(
                        font: boldFont,
                        fontSize: 9.5,
                        color: navy,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );

    return doc.save();
  }

  pw.Widget _sectionTitle(
    String title,
    PdfColor navy,
    PdfColor gold,
    pw.Font boldFont,
  ) {
    return pw.Row(
      children: [
        pw.Container(
          width: 4,
          height: 16,
          decoration: pw.BoxDecoration(
            color: gold,
            borderRadius: const pw.BorderRadius.all(pw.Radius.circular(2)),
          ),
        ),
        pw.SizedBox(width: 8),
        pw.Text(
          title,
          style: pw.TextStyle(font: boldFont, fontSize: 13.5, color: navy),
        ),
      ],
    );
  }

  pw.Widget _infoRow(String label, String value, pw.Font boldFont) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 130,
            child: pw.Text(
              label,
              style: pw.TextStyle(font: boldFont, fontSize: 11),
            ),
          ),
          pw.Expanded(
            child: pw.Text(
              value,
              style: const pw.TextStyle(fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }

  /// Opens the native print/save/share sheet for a case PDF summary.
  Future<void> previewAndShareCase(LegalCase legalCase) async {
    final safeNum = legalCase.caseNumber.replaceAll(RegExp(r'[^\w-]+'), '_');
    await Printing.layoutPdf(
      name: 'case_$safeNum.pdf',
      onLayout: (_) => buildCaseSummaryPdf(legalCase),
    );
  }

  /// Directly shares the PDF bytes via the system share sheet.
  Future<void> shareCasePdfBytes(LegalCase legalCase) async {
    final bytes = await buildCaseSummaryPdf(legalCase);
    final safeNum = legalCase.caseNumber.replaceAll(RegExp(r'[^\w-]+'), '_');
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'case_$safeNum.pdf',
      subject: 'ملخص القضية ${legalCase.caseNumber}',
    );
  }
}
