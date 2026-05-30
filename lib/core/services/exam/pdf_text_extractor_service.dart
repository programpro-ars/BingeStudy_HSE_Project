import 'package:flutter/foundation.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

import '../platform/logger_service.dart';

/// Information about a PDF document's structure and content.
class PdfDocumentInfo {
  final int pageCount;
  final bool hasTextLayer;
  final int estimatedTextLength;
  final bool isEncrypted;

  const PdfDocumentInfo({
    required this.pageCount,
    required this.hasTextLayer,
    required this.estimatedTextLength,
    this.isEncrypted = false,
  });
}

/// Interface for PDF text extraction and analysis.
abstract class IPdfTextExtractorService {
  /// Analyze a PDF document to determine page count, text layer presence, etc.
  PdfDocumentInfo analyzeDocument(Uint8List bytes);

  /// Extract text from each page individually.
  /// Returns a list where index = page index, value = extracted text.
  List<String> extractTextByPage(Uint8List bytes);

}

/// Implementation using syncfusion_flutter_pdf for reliable PDF text extraction.
class PdfTextExtractorService implements IPdfTextExtractorService {
  static const int _minCharsForTextLayer = 50;

  @override
  PdfDocumentInfo analyzeDocument(Uint8List bytes) {
    PdfDocument? document;
    try {
      document = PdfDocument(inputBytes: bytes);
      final pageCount = document.pages.count;

      // Sample first few pages to detect text layer
      final samplesToCheck = pageCount.clamp(1, 3);
      var totalTextLength = 0;
      final extractor = PdfTextExtractor(document);

      for (var i = 0; i < samplesToCheck; i++) {
        try {
          final text = extractor.extractText(startPageIndex: i, endPageIndex: i);
          totalTextLength += text.length;
        } catch (e) {
          logger.debug(
            'Could not extract text from page $i',
            tag: 'PdfTextExtractor',
          );
        }
      }

      final avgCharsPerPage =
          samplesToCheck > 0 ? totalTextLength ~/ samplesToCheck : 0;
      final hasTextLayer = avgCharsPerPage >= _minCharsForTextLayer;

      // Estimate total text length based on sample
      final estimatedTotal = avgCharsPerPage * pageCount;

      return PdfDocumentInfo(
        pageCount: pageCount,
        hasTextLayer: hasTextLayer,
        estimatedTextLength: estimatedTotal,
      );
    } catch (e) {
      // Password-protected or corrupted PDFs throw exceptions
      final msg = e.toString().toLowerCase();
      if (msg.contains('password') || msg.contains('encrypted')) {
        return const PdfDocumentInfo(
          pageCount: 0,
          hasTextLayer: false,
          estimatedTextLength: 0,
          isEncrypted: true,
        );
      }
      rethrow;
    } finally {
      document?.dispose();
    }
  }

  @override
  List<String> extractTextByPage(Uint8List bytes) {
    PdfDocument? document;
    try {
      document = PdfDocument(inputBytes: bytes);
      final pageCount = document.pages.count;
      final extractor = PdfTextExtractor(document);
      final pages = <String>[];

      for (var i = 0; i < pageCount; i++) {
        try {
          final text = extractor.extractText(startPageIndex: i, endPageIndex: i);
          pages.add(text);
        } catch (e) {
          logger.warning(
            'Failed to extract text from page $i',
            tag: 'PdfTextExtractor',
            error: e,
          );
          pages.add('');
        }
      }

      return pages;
    } finally {
      document?.dispose();
    }
  }

  /// For testing: allows injection of a mock.
  @visibleForTesting
  static IPdfTextExtractorService? testInstance;
}
