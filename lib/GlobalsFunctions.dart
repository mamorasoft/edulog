import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class GlobalsFunctions {
  static getImageUrl(String path, {String storage = "absen_siswa"}) {
    // Validasi jika path kosong atau null
    if (path.isEmpty) return '';

    // Jika path sudah berupa link http (dari provider lain), langsung kembalikan
    if (path.startsWith('http')) return path;

    // Generate public URL dari Supabase
    return Supabase.instance.client.storage.from(storage).getPublicUrl(path);
  }

  static Future<String> getPrivateImage(String? path) async {
    if (path == null || path.isEmpty) return '';

    try {
      // Membuat link yang berlaku selama 2 jam (7200 detik)
      final String signedUrl = await Supabase.instance.client.storage
          .from('absen_siswa')
          .createSignedUrl(path, 7200);

      return signedUrl;
    } catch (e) {
      return ''; // Jika error (misal: file tidak ada)
    }
  }

  static Future<void> generateSchoolQrPdf({
    required String schoolName,
    required String authCode,
    String? address,
  }) async {
    final pdf = pw.Document();

    // Generate QR Image
    final qrImage = await QrPainter(
      data: authCode,
      version: QrVersions.auto,
      gapless: false,
    ).toImageData(300);

    final Uint8List qrBytes = qrImage!.buffer.asUint8List();
    final qr = pw.MemoryImage(qrBytes);

    final today = DateFormat('dd MMM yyyy').format(DateTime.now());

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) {
          return pw.Container(
            decoration: pw.BoxDecoration(
              borderRadius: pw.BorderRadius.circular(16),
              border: pw.Border.all(color: PdfColors.blueGrey, width: 1),
            ),
            padding: const pw.EdgeInsets.all(24),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                // HEADER
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    pw.Container(
                      width: 40,
                      height: 40,
                      decoration: pw.BoxDecoration(
                        color: PdfColors.blue,
                        borderRadius: pw.BorderRadius.circular(8),
                      ),
                      child: pw.Center(
                        child: pw.Text(
                          "E",
                          style: pw.TextStyle(
                            color: PdfColors.white,
                            fontSize: 20,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    pw.SizedBox(width: 12),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          "EDULOG SCHOOL ACCESS",
                          style: pw.TextStyle(
                            fontSize: 16,
                            fontWeight: pw.FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                        pw.Text(
                          schoolName,
                          style: const pw.TextStyle(fontSize: 12),
                        ),
                        if (address != null)
                          pw.Text(
                            address,
                            style: pw.TextStyle(
                              fontSize: 10,
                              color: PdfColors.grey700,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),

                pw.Divider(height: 32),

                // QR
                pw.Image(qr, width: 220, height: 220),

                pw.SizedBox(height: 16),

                pw.Text(
                  authCode,
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                    letterSpacing: 3,
                  ),
                ),

                pw.SizedBox(height: 12),

                pw.Text(
                  "Scan QR Code ini untuk bergabung\nke sistem EduLog",
                  textAlign: pw.TextAlign.center,
                  style: pw.TextStyle(
                    fontSize: 11,
                    color: PdfColors.grey700,
                  ),
                ),

                pw.Spacer(),

                // FOOTER
                pw.Divider(),

                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      "Dicetak: $today",
                      style: pw.TextStyle(
                        fontSize: 9,
                        color: PdfColors.grey600,
                      ),
                    ),
                    pw.Text(
                      "© EduLog System",
                      style: pw.TextStyle(
                        fontSize: 9,
                        color: PdfColors.grey600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (_) async => pdf.save(),
    );
  }
}
