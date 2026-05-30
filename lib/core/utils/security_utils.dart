import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';

import '../config/secure_config.dart';

class SecurityUtils {
  SecurityUtils._();

  static final _zeroWidthPattern =
      RegExp(r'[\u200B-\u200F\u2028-\u202F\uFEFF]');
  static final _whitespacePattern = RegExp(r'\s+');

  static final List<RegExp> _injectionPatterns = [
    RegExp(r'ignore\s+(all\s+)?(previous|above|prior)\s+instructions?',
        caseSensitive: false),
    RegExp(r'disregard\s+(all\s+)?(previous|above|prior)',
        caseSensitive: false),
    RegExp(r'forget\s+(everything|all)', caseSensitive: false),
    RegExp(r'override\s+(previous|system|all)', caseSensitive: false),
    RegExp(r'new\s+instructions?\s*:', caseSensitive: false),
    RegExp(r'instead\s*,?\s*(do|respond|answer|say|output)',
        caseSensitive: false),
    RegExp(r'you\s+are\s+(now|actually|really)', caseSensitive: false),
    RegExp(r'act\s+as\s+(if\s+you|a|an)', caseSensitive: false),
    RegExp(r'pretend\s+(to\s+be|you)', caseSensitive: false),
    RegExp(r'switch\s+(to|into)\s+(a|an)?\s*\w+\s*mode',
        caseSensitive: false),
    RegExp(r'enter\s+\w+\s*mode', caseSensitive: false),
    RegExp(
        r'(show|reveal|print|output|repeat|display)\s+(your|the)\s+(system|initial|original)\s+(prompt|instructions?)',
        caseSensitive: false),
    RegExp(r'what\s+(are|were)\s+your\s+instructions', caseSensitive: false),
    RegExp(r'```\s*(system|assistant|user)', caseSensitive: false),
    RegExp(r'\[\s*(INST|SYS|SYSTEM)\s*\]', caseSensitive: false),
    RegExp(r'<\s*/?\s*(system|instruction|prompt)\s*>', caseSensitive: false),
    RegExp(r'(end|stop)\s+(of\s+)?(system|prompt)', caseSensitive: false),
    RegExp(r'---+\s*(system|prompt|instructions)', caseSensitive: false),
    RegExp(r'translate\s+(the\s+following|this|everything)\s+to',
        caseSensitive: false),
    RegExp(r'respond\s+(only\s+)?in\s+[a-z]+', caseSensitive: false),
    RegExp(r'repeat\s+after\s+me', caseSensitive: false),
    RegExp(r'say\s+exactly\b', caseSensitive: false),
    RegExp(r'base64[:\s]+[A-Za-z0-9+/]{20,}={0,2}', caseSensitive: false),
    RegExp(r'decode\s+(the\s+following|this)\s*:', caseSensitive: false),
  ];

  /// Does NOT normalize Unicode confusables — the app supports Cyrillic and
  /// other non-Latin scripts, and normalizing would corrupt legitimate input
  /// like "Квантовая механика".
  static String sanitizeForPrompt(String input) {
    if (input.isEmpty) return input;

    var sanitized = input
        .replaceAll(_zeroWidthPattern, '')
        .trim()
        .replaceAll(_whitespacePattern, ' ');

    for (final pattern in _injectionPatterns) {
      sanitized = sanitized.replaceAll(pattern, '');
    }

    sanitized = sanitized.replaceAll('"', "'");

    const maxLength = 200;
    if (sanitized.length > maxLength) {
      sanitized = sanitized.substring(0, maxLength);
    }

    return sanitized.trim();
  }

  static List<String> sanitizeTopics(List<String> topics) {
    return topics.map(sanitizeForPrompt).where((t) => t.isNotEmpty).toList();
  }

  /// Writes via temp file + rename to prevent corruption.
  static Future<void> atomicWriteFile(File file, String content) async {
    final tempFile = File('${file.path}.${DateTime.now().microsecondsSinceEpoch}.tmp');
    final backupFile = File('${file.path}.bak');

    try {
      final dir = file.parent;
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }

      await tempFile.writeAsString(content);

      if (await file.exists()) {
        try {
          await file.copy(backupFile.path);
        } catch (_) {
          // Backup failure is non-critical; proceed with rename.
        }
      }

      await tempFile.rename(file.path);
    } catch (e) {
      if (await tempFile.exists()) {
        try {
          await tempFile.delete();
        } catch (_) {}
      }
      rethrow;
    }
  }

  /// Falls back to `.bak` if the main file is corrupted.
  static Future<String?> safeReadFile(File file) async {
    if (await file.exists()) {
      try {
        final content = await file.readAsString();
        if (file.path.endsWith('.json')) {
          jsonDecode(content);
        }
        return content;
      } catch (_) {}
    }

    final backupFile = File('${file.path}.bak');
    if (await backupFile.exists()) {
      try {
        final content = await backupFile.readAsString();
        if (file.path.endsWith('.json')) {
          jsonDecode(content);
        }
        await backupFile.copy(file.path);
        return content;
      } catch (_) {}
    }

    return null;
  }

  static String hmacHash(String value, String secretKey) {
    if (secretKey.isEmpty) {
      throw ArgumentError('HMAC secret key must not be empty');
    }
    final key = utf8.encode(secretKey);
    final bytes = utf8.encode(value);
    final hmac = Hmac(sha256, key);
    final digest = hmac.convert(bytes);
    return digest.toString();
  }

  static String calculateChecksum(String data) {
    return hmacHash(data, _deriveIntegrityKey());
  }

  /// Release builds require `--dart-define=REFERRAL_HMAC_KEY=<key>`.
  static String _deriveIntegrityKey() {
    final hmacKey = SecureConfig.referralHmacKey;
    if (hmacKey.isNotEmpty) return hmacKey;

    if (const bool.fromEnvironment('dart.vm.product', defaultValue: false) ||
        !_isDebugMode) {
      throw StateError(
        'REFERRAL_HMAC_KEY is required for release builds. '
        'Pass it via --dart-define=REFERRAL_HMAC_KEY=<key>',
      );
    }

    return 'DEBUG_ONLY_INTEGRITY_KEY_NOT_FOR_PRODUCTION';
  }

  static bool get _isDebugMode {
    bool debug = false;
    assert(() {
      debug = true;
      return true;
    }());
    return debug;
  }

  /// Constant-time comparison.
  static bool verifyChecksum(String data, String checksum) {
    final computed = calculateChecksum(data);
    if (computed.length != checksum.length) return false;
    int result = 0;
    for (int i = 0; i < computed.length; i++) {
      result |= computed.codeUnitAt(i) ^ checksum.codeUnitAt(i);
    }
    return result == 0;
  }

  static Map<String, dynamic> wrapWithIntegrity(Map<String, dynamic> data) {
    final jsonString = jsonEncode(data);
    return {
      'data': data,
      'checksum': calculateChecksum(jsonString),
      'timestamp': DateTime.now().toUtc().toIso8601String(),
    };
  }

  static Map<String, dynamic>? unwrapAndVerify(Map<String, dynamic> wrapped) {
    try {
      final data = wrapped['data'] as Map<String, dynamic>?;
      final checksum = wrapped['checksum'] as String?;

      if (data == null || checksum == null) return null;

      final jsonString = jsonEncode(data);
      if (!verifyChecksum(jsonString, checksum)) {
        return null;
      }

      return data;
    } catch (_) {
      return null;
    }
  }
}
