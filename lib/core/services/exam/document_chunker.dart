/// A chunk of document text with page range metadata.
class DocumentChunk {
  final String text;
  final int startPage;
  final int endPage;
  final int chunkIndex;
  final int totalChunks;

  const DocumentChunk({
    required this.text,
    required this.startPage,
    required this.endPage,
    required this.chunkIndex,
    required this.totalChunks,
  });
}

/// Splits per-page extracted text into chunks suitable for LLM processing.
///
/// Chunks at page boundaries so no page is split across chunks.
class DocumentChunker {
  /// Maximum characters per chunk (~7,500 tokens at ~4 chars/token).
  static const int defaultMaxCharsPerChunk = 30000;

  /// Split page texts into chunks respecting page boundaries.
  ///
  /// Each chunk stays under [maxCharsPerChunk] characters. If a single page
  /// exceeds the limit, it gets its own chunk (truncated content is still
  /// better than dropping it entirely).
  static List<DocumentChunk> chunkDocument(
    List<String> pageTexts, {
    int maxCharsPerChunk = defaultMaxCharsPerChunk,
  }) {
    if (pageTexts.isEmpty) return [];

    final chunks = <DocumentChunk>[];
    var currentChunkPages = <String>[];
    var currentChunkLength = 0;
    var chunkStartPage = 0;

    for (var i = 0; i < pageTexts.length; i++) {
      final pageText = pageTexts[i];

      // If adding this page would exceed the limit, flush the current chunk
      if (currentChunkPages.isNotEmpty &&
          currentChunkLength + pageText.length > maxCharsPerChunk) {
        chunks.add(DocumentChunk(
          text: currentChunkPages.join('\n\n--- Page Break ---\n\n'),
          startPage: chunkStartPage,
          endPage: i - 1,
          chunkIndex: chunks.length,
          totalChunks: 0, // patched below
        ));
        currentChunkPages = [];
        currentChunkLength = 0;
        chunkStartPage = i;
      }

      currentChunkPages.add(pageText);
      currentChunkLength += pageText.length;
    }

    // Flush remaining pages
    if (currentChunkPages.isNotEmpty) {
      chunks.add(DocumentChunk(
        text: currentChunkPages.join('\n\n--- Page Break ---\n\n'),
        startPage: chunkStartPage,
        endPage: pageTexts.length - 1,
        chunkIndex: chunks.length,
        totalChunks: 0,
      ));
    }

    // Patch totalChunks now that we know the final count
    final total = chunks.length;
    return [
      for (final c in chunks)
        DocumentChunk(
          text: c.text,
          startPage: c.startPage,
          endPage: c.endPage,
          chunkIndex: c.chunkIndex,
          totalChunks: total,
        ),
    ];
  }
}
