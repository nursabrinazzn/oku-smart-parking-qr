import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../utils/file_downloader.dart';

class QRGeneratorScreen extends StatelessWidget {
  const QRGeneratorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final slots = ['OKU-01', 'OKU-02', 'OKU-03', 'OKU-04'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Parking Slot QR Codes'),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 260,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 0.85,
          ),
          itemCount: slots.length,
          itemBuilder: (context, index) {
            final slotId = slots[index];
            return Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => _showEnlargedQR(context, slotId),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        slotId,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      QrImageView(
                        data: slotId,
                        version: QrVersions.auto,
                        size: 130,
                        backgroundColor: Colors.white,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Tap to enlarge',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _showEnlargedQR(BuildContext pageContext, String slotId) {
    var isExporting = false;
    String? exportError;

    showDialog<void>(
      context: pageContext,
      barrierDismissible: false,
      builder:
          (dialogContext) => StatefulBuilder(
            builder: (dialogContext, setDialogState) {
              Future<void> runExport(
                Future<bool> Function() action,
                String successMessage,
              ) async {
                setDialogState(() {
                  isExporting = true;
                  exportError = null;
                });

                try {
                  final succeeded = await action();
                  if (!dialogContext.mounted) return;

                  if (!succeeded) {
                    setDialogState(() {
                      isExporting = false;
                      exportError = 'Printing was cancelled.';
                    });
                    return;
                  }

                  Navigator.of(dialogContext).pop();
                  ScaffoldMessenger.of(
                    pageContext,
                  ).showSnackBar(SnackBar(content: Text(successMessage)));
                } catch (error) {
                  if (!dialogContext.mounted) return;
                  setDialogState(() {
                    isExporting = false;
                    exportError = 'Could not export QR code: $error';
                  });
                }
              }

              Widget actionButton(
                IconData icon,
                String label,
                VoidCallback? onPressed,
              ) {
                return Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: onPressed,
                        tooltip: label,
                        icon: Icon(icon),
                      ),
                      Text(
                        label,
                        maxLines: 1,
                        style: Theme.of(dialogContext).textTheme.labelSmall,
                      ),
                    ],
                  ),
                );
              }

              return AlertDialog(
                title: Text(slotId, textAlign: TextAlign.center),
                scrollable: true,
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 220,
                      height: 220,
                      child: Center(
                        child: QrImageView(
                          data: slotId,
                          version: QrVersions.auto,
                          size: 200,
                          backgroundColor: Colors.white,
                        ),
                      ),
                    ),
                    if (isExporting) ...[
                      const SizedBox(height: 12),
                      const LinearProgressIndicator(),
                    ],
                    if (exportError != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        exportError!,
                        style: TextStyle(
                          color: Theme.of(pageContext).colorScheme.error,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                    const SizedBox(height: 8),
                    const Text('Save or print'),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        if (kIsWeb)
                          actionButton(
                            Icons.image_outlined,
                            'Save PNG',
                            isExporting
                                ? null
                                : () => runExport(
                                  () => _downloadPng(slotId),
                                  'Saved $slotId as PNG.',
                                ),
                          ),
                        if (kIsWeb)
                          actionButton(
                            Icons.picture_as_pdf_outlined,
                            'Save PDF',
                            isExporting
                                ? null
                                : () => runExport(
                                  () => _downloadPdf(slotId),
                                  'Saved $slotId as PDF.',
                                ),
                          ),
                        actionButton(
                          Icons.print_outlined,
                          'Print',
                          isExporting
                              ? null
                              : () => runExport(
                                () => _printPdf(slotId),
                                'Print dialog opened for $slotId.',
                              ),
                        ),
                      ],
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed:
                        isExporting
                            ? null
                            : () => Navigator.of(dialogContext).pop(),
                    child: const Text('Close'),
                  ),
                ],
              );
            },
          ),
    );
  }

  Future<bool> _downloadPng(String slotId) async {
    final pngBytes = await _renderQrPng(slotId);
    downloadFileWeb(pngBytes, 'parking_${slotId}_qr.png', 'image/png');
    return true;
  }

  Future<bool> _downloadPdf(String slotId) async {
    final pngBytes = await _renderQrPng(slotId);
    final pdfBytes = await _createPdf(slotId, pngBytes);
    downloadFileWeb(pdfBytes, 'parking_${slotId}_qr.pdf', 'application/pdf');
    return true;
  }

  Future<bool> _printPdf(String slotId) async {
    final pngBytes = await _renderQrPng(slotId);
    final pdfBytes = await _createPdf(slotId, pngBytes);
    return Printing.layoutPdf(
      name: 'parking_${slotId}_qr.pdf',
      onLayout: (_) async => pdfBytes,
    );
  }

  Future<Uint8List> _renderQrPng(String slotId) async {
    const imageSize = 1024;
    const quietZone = 72.0;
    const qrSize = imageSize - (quietZone * 2);
    final painter = QrPainter(
      data: slotId,
      version: QrVersions.auto,
      gapless: true,
    );
    final recorder = ui.PictureRecorder();
    final canvas =
        ui.Canvas(recorder)
          ..drawColor(Colors.white, ui.BlendMode.src)
          ..save()
          ..translate(quietZone, quietZone);

    painter.paint(canvas, const ui.Size(qrSize, qrSize));
    canvas.restore();

    final picture = recorder.endRecording();
    final image = await picture.toImage(imageSize, imageSize);
    try {
      final imageData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (imageData == null) {
        throw StateError('Could not encode the QR code as a PNG image.');
      }

      return Uint8List.fromList(
        imageData.buffer.asUint8List(
          imageData.offsetInBytes,
          imageData.lengthInBytes,
        ),
      );
    } finally {
      image.dispose();
    }
  }

  Future<Uint8List> _createPdf(String slotId, Uint8List pngBytes) async {
    final document = pw.Document();
    document.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build:
            (context) => pw.Center(
              child: pw.Column(
                mainAxisAlignment: pw.MainAxisAlignment.center,
                children: [
                  pw.Text(
                    'Parking Slot $slotId',
                    style: const pw.TextStyle(
                      fontSize: 28,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 24),
                  pw.Image(pw.MemoryImage(pngBytes), width: 320, height: 320),
                ],
              ),
            ),
      ),
    );
    return document.save();
  }
}
