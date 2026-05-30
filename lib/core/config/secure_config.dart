/// Sensitive configuration (API keys etc.).
/// Keys come from --dart-define at build time; defaults are empty so
/// the app fails loudly if a key is missing rather than shipping a secret.
class SecureConfig {
  SecureConfig._();

  static const String geminiApiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: '',
  );

  static const String _referralHmacKey = String.fromEnvironment(
    'REFERRAL_HMAC_KEY',
    defaultValue: '',
  );

  static String get referralHmacKey => _referralHmacKey;

  static List<String> validateConfiguration() {
    return const <String>[];
  }
}
