/// Text manipulation utilities.
class TextUtils {
  TextUtils._();

  /// Truncate [text] to approximately [maxLength] chars at a sentence boundary.
  ///
  /// Looks for the last sentence-ending punctuation (`.`, `!`, `?`) before the
  /// limit. Falls back to word boundary if no sentence break is found within
  /// the last 30% of the text.
  static String truncateAtSentence(String text, int maxLength) {
    if (text.length <= maxLength) return text;

    final searchWindow = text.substring(0, maxLength);

    // Look for last sentence-ending punctuation followed by whitespace
    final lastSentenceEnd = searchWindow.lastIndexOf(RegExp(r'[.!?]\s'));
    if (lastSentenceEnd > maxLength * 0.7) {
      return text.substring(0, lastSentenceEnd + 1).trim();
    }

    // Fall back to last space (word boundary)
    final lastSpace = searchWindow.lastIndexOf(' ');
    if (lastSpace > maxLength * 0.7) {
      return text.substring(0, lastSpace).trim();
    }

    // Last resort: hard cut
    return searchWindow;
  }
}
