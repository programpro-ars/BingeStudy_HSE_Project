import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import '../../core/app_theme.dart';

/// Pre-compiled regex patterns for LaTeX parsing (avoid recompilation overhead)
class _LatexPatterns {
  static final displayMathBracket = RegExp(r'\\\[(.*?)\\\]', dotAll: true);
  static final inlineMathParen = RegExp(r'\\\((.*?)\\\)', dotAll: true);
  static final displayMathDollar = RegExp(r'\$\$(.*?)\$\$', dotAll: true);
  static final mathPattern = RegExp(r'\$([^\$\n]+?)\$');
  static final headerPattern = RegExp(r'^(#{1,6})\s+(.+)$');
  static final numberedPattern = RegExp(r'^(\d+)\.\s+(.+)$');
  static final formatPattern = RegExp(
    r'(\*\*\*(.+?)\*\*\*)|' // Bold+underline ***text***
    r'(\*\*(.+?)\*\*)|' // Bold **text**
    r'(__(.+?)__)|' // Bold __text__
    r'(`([^`]+)`)|' // Inline code `code`
    r'(\*([^*]+)\*)|' // Italic *text*
    r'(_([^_]+)_)', // Italic _text_
  );
}

/// Represents a parsed segment of LaTeX text
class _LatexSegment {
  final String content;
  final bool isMath;

  const _LatexSegment(this.content, this.isMath);
}

/// LRU cache for parsed LaTeX segments
class _LatexCache {
  static const int _maxSize = 100;
  static final LinkedHashMap<String, List<_LatexSegment>> _cache = LinkedHashMap();

  static List<_LatexSegment>? get(String key) {
    final value = _cache.remove(key);
    if (value != null) {
      _cache[key] = value; // Move to end (most recently used)
      return value;
    }
    return null;
  }

  static void put(String key, List<_LatexSegment> value) {
    _cache.remove(key);
    if (_cache.length >= _maxSize) {
      _cache.remove(_cache.keys.first); // Evict oldest
    }
    _cache[key] = value;
  }
}

/// Normalizes various LaTeX delimiter formats to the standard $...$ format.
/// Handles delimiters from various AI models (Gemini, ChatGPT, etc.)
String _normalizeLatex(String text) {
  String result = text;

  // Step 1a: Handle triple-escaped backslashes (from nested JSON encoding)
  result = result.replaceAll(r'\\\(', r'\(');
  result = result.replaceAll(r'\\\)', r'\)');
  result = result.replaceAll(r'\\\[', r'\[');
  result = result.replaceAll(r'\\\]', r'\]');

  // Step 1b: Handle double-escaped backslashes (from JSON parsing)
  result = result.replaceAll(r'\\(', r'\(');
  result = result.replaceAll(r'\\)', r'\)');
  result = result.replaceAll(r'\\[', r'\[');
  result = result.replaceAll(r'\\]', r'\]');

  // Step 2: Convert \[...\] display math to $...$
  result = result.replaceAllMapped(
    _LatexPatterns.displayMathBracket,
    (match) => '\$${match.group(1)}\$',
  );

  // Step 3: Convert \(...\) inline math to $...$
  result = result.replaceAllMapped(
    _LatexPatterns.inlineMathParen,
    (match) => '\$${match.group(1)}\$',
  );

  // Step 4: Convert $$...$$ display math to $...$
  result = result.replaceAllMapped(
    _LatexPatterns.displayMathDollar,
    (match) => '\$${match.group(1)}\$',
  );

  return result;
}

/// Finds the substring inside balanced braces starting at [openIndex].
/// Returns null if braces are unbalanced or [openIndex] doesn't point to `{`.
String? _matchBalancedBraces(String text, int openIndex) {
  if (openIndex >= text.length || text[openIndex] != '{') return null;
  int depth = 0;
  for (int i = openIndex; i < text.length; i++) {
    if (text[i] == '{') depth++;
    if (text[i] == '}') depth--;
    if (depth == 0) return text.substring(openIndex + 1, i);
  }
  return null;
}

/// Replaces `\command{...}` with `\replacement{...}`, handling nested braces.
String _replaceCommand(String input, String command, String replacement) {
  final tag = '\\$command{';
  var result = input;
  var searchFrom = 0;
  while (true) {
    final idx = result.indexOf(tag, searchFrom);
    if (idx == -1) break;
    final braceStart = idx + tag.length - 1; // index of '{'
    final inner = _matchBalancedBraces(result, braceStart);
    if (inner == null) {
      searchFrom = idx + tag.length;
      continue;
    }
    final fullMatchEnd = braceStart + 1 + inner.length + 1; // past closing '}'
    final replaced = '\\$replacement{$inner}';
    result = result.substring(0, idx) + replaced + result.substring(fullMatchEnd);
    searchFrom = idx + replaced.length;
  }
  return result;
}

/// Strips `\command{...}` keeping only the inner content, handling nested braces.
String _stripCommand(String input, String command) {
  final tag = '\\$command{';
  var result = input;
  var searchFrom = 0;
  while (true) {
    final idx = result.indexOf(tag, searchFrom);
    if (idx == -1) break;
    final braceStart = idx + tag.length - 1;
    final inner = _matchBalancedBraces(result, braceStart);
    if (inner == null) {
      searchFrom = idx + tag.length;
      continue;
    }
    final fullMatchEnd = braceStart + 1 + inner.length + 1;
    result = result.substring(0, idx) + inner + result.substring(fullMatchEnd);
    searchFrom = idx + inner.length;
  }
  return result;
}

/// Sanitizes LaTeX content by replacing unsupported commands with
/// compatible alternatives for flutter_math_fork.
String _sanitizeLatex(String latex) {
  String result = latex.trim();

  // Replace longest-prefix commands first to avoid \text matching \textbf
  // \textbf{} → \mathbf{}
  result = _replaceCommand(result, 'textbf', 'mathbf');

  // \textit{} → \mathit{}
  result = _replaceCommand(result, 'textit', 'mathit');

  // \text{} → \mathrm{} (supported equivalent) — after textbf/textit
  result = _replaceCommand(result, 'text', 'mathrm');

  // \operatorname{} → \mathrm{}
  result = _replaceCommand(result, 'operatorname', 'mathrm');

  // Strip \boxed{} → keep inner content
  result = _stripCommand(result, 'boxed');

  // Strip \cancel{} → keep inner content
  result = _stripCommand(result, 'cancel');

  // Strip \hspace{} and \vspace{} → space (args like "1cm" should not be visible)
  result = result.replaceAll(RegExp(r'\\[hv]space\{[^}]*\}'), ' ');

  // Strip \color{}{} → strip \color{...} then the remaining content stays
  // Handle \color{X}{Y} by stripping the color command and its first arg
  var colorTag = '\\color{';
  var colorSearch = 0;
  while (true) {
    final idx = result.indexOf(colorTag, colorSearch);
    if (idx == -1) break;
    final braceStart = idx + colorTag.length - 1;
    final colorArg = _matchBalancedBraces(result, braceStart);
    if (colorArg == null) {
      colorSearch = idx + colorTag.length;
      continue;
    }
    // Remove \color{...} prefix, leaving the second {content} intact
    final afterFirstArg = braceStart + 1 + colorArg.length + 1;
    result = result.substring(0, idx) + result.substring(afterFirstArg);
    colorSearch = idx;
  }

  // Unwrap \begin{...} and \end{...} environment wrappers
  result = result.replaceAll(RegExp(r'\\begin\{[^}]+\}'), '');
  result = result.replaceAll(RegExp(r'\\end\{[^}]+\}'), '');

  // Strip \underbrace{} and \overbrace{} → keep content
  result = _stripCommand(result, 'underbrace');
  result = _stripCommand(result, 'overbrace');

  return result;
}

class LatexText extends StatelessWidget {
  final String text;
  final TextStyle style;
  final WrapAlignment alignment;

  const LatexText(this.text,
      {super.key, required this.style, this.alignment = WrapAlignment.center});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Adjust font size based on available width for better responsiveness
        final adjustedStyle = constraints.maxWidth < 350
            ? style.copyWith(fontSize: (style.fontSize ?? 16) * 0.9)
            : style;
        return _buildLatexText(text, adjustedStyle, alignment: alignment);
      },
    );
  }

  Widget _buildLatexText(String text, TextStyle style,
      {WrapAlignment alignment = WrapAlignment.center}) {
    // Get cached segments or parse new ones
    final segments = _getOrParseSegments(text);

    // Build widgets from cached segments
    List<Widget> children = [];
    for (final segment in segments) {
      if (segment.isMath) {
        final sanitized = _sanitizeLatex(segment.content);
        try {
          children.add(Math.tex(
            sanitized,
            textStyle: style,
            onErrorFallback: (err) => Text(
              segment.content,
              style: style.copyWith(fontStyle: FontStyle.italic),
              overflow: TextOverflow.visible,
              softWrap: true,
            ),
          ));
        } catch (e) {
          children.add(Text(
            segment.content,
            style: style.copyWith(fontStyle: FontStyle.italic),
            overflow: TextOverflow.visible,
            softWrap: true,
          ));
        }
      } else {
        children.add(Text(
          segment.content,
          style: style,
          overflow: TextOverflow.visible,
          softWrap: true,
        ));
      }
    }

    // Handle empty case
    if (children.isEmpty) {
      children.add(Text(
        text,
        style: style,
        overflow: TextOverflow.visible,
        softWrap: true,
      ));
    }

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      alignment: alignment,
      spacing: 4,
      runSpacing: 4,
      children: children,
    );
  }

  /// Get cached segments or parse and cache new ones
  List<_LatexSegment> _getOrParseSegments(String text) {
    // Check cache first
    final cached = _LatexCache.get(text);
    if (cached != null) return cached;

    // Parse and cache
    final normalizedText = _normalizeLatex(text);
    List<_LatexSegment> segments = [];

    int lastEnd = 0;

    for (final match in _LatexPatterns.mathPattern.allMatches(normalizedText)) {
      // Add text before math segment
      if (match.start > lastEnd) {
        final textSegment = normalizedText.substring(lastEnd, match.start);
        if (textSegment.isNotEmpty) {
          segments.add(_LatexSegment(textSegment, false));
        }
      }

      // Add math segment
      final mathContent = match.group(1) ?? '';
      if (mathContent.isNotEmpty) {
        segments.add(_LatexSegment(mathContent, true));
      }

      lastEnd = match.end;
    }

    // Add remaining text
    if (lastEnd < normalizedText.length) {
      final remaining = normalizedText.substring(lastEnd);
      if (remaining.isNotEmpty) {
        segments.add(_LatexSegment(remaining, false));
      }
    }

    // Cache and return
    _LatexCache.put(text, segments);
    return segments;
  }
}

class MarkdownLatexText extends StatelessWidget {
  final String text;
  final TextStyle baseStyle;

  const MarkdownLatexText(this.text, {super.key, required this.baseStyle});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Adjust font size and spacing based on available width
        final adjustedStyle = constraints.maxWidth < 350
            ? baseStyle.copyWith(fontSize: (baseStyle.fontSize ?? 14) * 0.9)
            : baseStyle;

        final leftPadding = constraints.maxWidth < 350 ? 8.0 : 12.0;

        List<Widget> blocks = [];
        List<String> lines = text.split('\n');

        for (String line in lines) {
          line = line.trim();
          if (line.isEmpty) {
            blocks.add(SizedBox(height: constraints.maxWidth < 350 ? 8 : 12));
            continue;
          }

          // Check for headers (# H1, ## H2, etc.)
          final headerMatch = _LatexPatterns.headerPattern.firstMatch(line);
          if (headerMatch != null) {
            final level = headerMatch.group(1)!.length;
            final content = headerMatch.group(2)!;
            final headerSizes = [24.0, 20.0, 18.0, 16.0, 15.0, 14.0];
            final fontSize = headerSizes[level - 1];

            blocks.add(Padding(
              padding: const EdgeInsets.only(bottom: 8, top: 4),
              child: _buildLineWithFormatting(
                content,
                adjustedStyle.copyWith(
                  fontSize: fontSize,
                  fontWeight: FontWeight.bold,
                ),
                maxMathWidth: constraints.maxWidth - 16,
              ),
            ));
            continue;
          }

          // Check for bullet points
          bool isBullet = line.startsWith('- ') || line.startsWith('* ');

          // Check for numbered lists
          final numberedMatch = _LatexPatterns.numberedPattern.firstMatch(line);

          String content;
          Widget? prefix;

          if (isBullet) {
            content = line.substring(2);
            prefix = Text('• ',
                style: adjustedStyle.copyWith(fontWeight: FontWeight.bold));
          } else if (numberedMatch != null) {
            content = numberedMatch.group(2)!;
            prefix = Text('${numberedMatch.group(1)}. ',
                style: adjustedStyle.copyWith(fontWeight: FontWeight.bold));
          } else {
            content = line;
          }

          Widget lineWidget = _buildLineWithFormatting(content, adjustedStyle, maxMathWidth: constraints.maxWidth - 16);

          if (prefix != null) {
            blocks.add(Padding(
              padding: EdgeInsetsDirectional.only(start: leftPadding, bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  prefix,
                  const SizedBox(width: 8),
                  Expanded(child: lineWidget),
                ],
              ),
            ));
          } else {
            blocks.add(Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: lineWidget,
            ));
          }
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: blocks,
        );
      },
    );
  }

  Widget _buildLineWithFormatting(String text, TextStyle style, {double maxMathWidth = 300}) {
    final normalized = _normalizeLatex(text);
    List<InlineSpan> spans = [];

    int lastEnd = 0;

    for (final match in _LatexPatterns.mathPattern.allMatches(normalized)) {
      // Process text before math
      if (match.start > lastEnd) {
        final textSegment = normalized.substring(lastEnd, match.start);
        spans.addAll(_processTextFormatting(textSegment, style));
      }

      // Add math
      final mathContent = match.group(1) ?? '';
      if (mathContent.isNotEmpty) {
        final sanitized = _sanitizeLatex(mathContent);
        try {
          spans.add(WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxMathWidth),
              child: Math.tex(
                sanitized,
                textStyle: style,
                onErrorFallback: (err) => Text(
                  mathContent,
                  style: style.copyWith(fontStyle: FontStyle.italic),
                ),
              ),
            ),
          ));
        } catch (e) {
          spans.add(TextSpan(
            text: mathContent,
            style: style.copyWith(fontStyle: FontStyle.italic),
          ));
        }
      }

      lastEnd = match.end;
    }

    // Process remaining text
    if (lastEnd < normalized.length) {
      spans.addAll(_processTextFormatting(normalized.substring(lastEnd), style));
    }

    // Handle case where there's no math
    if (spans.isEmpty) {
      spans.addAll(_processTextFormatting(normalized, style));
    }

    return RichText(
      text: TextSpan(children: spans),
      overflow: TextOverflow.visible,
      softWrap: true,
    );
  }

  /// Process text formatting: bold, italic, inline code
  List<InlineSpan> _processTextFormatting(String text, TextStyle style) {
    List<InlineSpan> spans = [];

    int lastEnd = 0;

    for (final match in _LatexPatterns.formatPattern.allMatches(text)) {
      // Add plain text before this match
      if (match.start > lastEnd) {
        spans.add(TextSpan(
          text: text.substring(lastEnd, match.start),
          style: style,
        ));
      }

      // Determine which group matched and apply formatting
      if (match.group(2) != null) {
        // Bold+underline ***text***
        spans.add(TextSpan(
          text: match.group(2),
          style: style.copyWith(
            fontWeight: FontWeight.bold,
            decoration: TextDecoration.underline,
            decorationColor: style.color,
          ),
        ));
      } else if (match.group(4) != null) {
        // Bold **text**
        spans.add(TextSpan(
          text: match.group(4),
          style: style.copyWith(fontWeight: FontWeight.bold),
        ));
      } else if (match.group(6) != null) {
        // Bold __text__
        spans.add(TextSpan(
          text: match.group(6),
          style: style.copyWith(fontWeight: FontWeight.bold),
        ));
      } else if (match.group(8) != null) {
        // Inline code `code`
        spans.add(TextSpan(
          text: match.group(8),
          style: style.copyWith(
            fontFamily: 'monospace',
            backgroundColor: AppTheme.overlay.withValues(alpha: 0.1),
          ),
        ));
      } else if (match.group(10) != null) {
        // Italic *text*
        spans.add(TextSpan(
          text: match.group(10),
          style: style.copyWith(fontStyle: FontStyle.italic),
        ));
      } else if (match.group(12) != null) {
        // Italic _text_
        spans.add(TextSpan(
          text: match.group(12),
          style: style.copyWith(fontStyle: FontStyle.italic),
        ));
      }

      lastEnd = match.end;
    }

    // Add remaining plain text
    if (lastEnd < text.length) {
      spans.add(TextSpan(
        text: text.substring(lastEnd),
        style: style,
      ));
    }

    // If no formatting found, return plain text
    if (spans.isEmpty) {
      spans.add(TextSpan(text: text, style: style));
    }

    return spans;
  }
}
