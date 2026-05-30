/// Unified translation system for scalable multi-language support.
///
/// This architecture supports:
/// - Easy addition of new languages
/// - Organized translations by feature/domain
/// - Type-safe translation keys
/// - Fallback to English for missing translations
library;

import 'translations/translations_ar.dart';
import 'translations/translations_cs.dart';
import 'translations/translations_de.dart';
import 'translations/translations_en.dart';
import 'translations/translations_es.dart';
import 'translations/translations_fr.dart';
import 'translations/translations_hi.dart';
import 'translations/translations_ja.dart';
import 'translations/translations_ru.dart';
import 'translations/translations_zh.dart';

/// Supported languages in the app
enum AppLanguage {
  en('en', 'English', '🇺🇸'),
  es('es', 'Español', '🇪🇸'),
  zh('zh', '中文', '🇨🇳'),
  hi('hi', 'हिन्दी', '🇮🇳'),
  fr('fr', 'Français', '🇫🇷'),
  de('de', 'Deutsch', '🇩🇪'),
  ru('ru', 'Русский', '🇷🇺'),
  ja('ja', '日本語', '🇯🇵'),
  ar('ar', 'العربية', '🇸🇦'),
  cs('cs', 'Čeština', '🇨🇿');

  final String code;
  final String nativeName;
  final String emoji;

  const AppLanguage(this.code, this.nativeName, this.emoji);

  /// English name of this language, used for AI prompts.
  String get englishName {
    switch (this) {
      case AppLanguage.en: return 'English';
      case AppLanguage.ru: return 'Russian';
      case AppLanguage.zh: return 'Chinese';
      case AppLanguage.es: return 'Spanish';
      case AppLanguage.de: return 'German';
      case AppLanguage.fr: return 'French';
      case AppLanguage.ja: return 'Japanese';
      case AppLanguage.cs: return 'Czech';
      case AppLanguage.hi: return 'Hindi';
      case AppLanguage.ar: return 'Arabic';
    }
  }

  static AppLanguage fromCode(String code) {
    return AppLanguage.values.firstWhere(
      (lang) => lang.code == code,
      orElse: () => AppLanguage.en,
    );
  }

  static List<String> get codes => values.map((l) => l.code).toList();
}

/// Central translations registry
/// All translations are organized by domain for maintainability
class Translations {
  Translations._();

  /// Get translation for a key in the specified language
  /// Falls back to English if not found
  static String get(String key, String languageCode) {
    final translations = _allTranslations[languageCode];
    if (translations != null && translations.containsKey(key)) {
      return translations[key]!;
    }
    // Fallback to English
    return _allTranslations['en']?[key] ?? key;
  }

  /// Combined translations from all languages
  static final Map<String, Map<String, String>> _allTranslations = {
    'cs': translationsCs,
    'de': translationsDe,
    'en': translationsEn,
    'es': translationsEs,
    'fr': translationsFr,
    'hi': translationsHi,
    'ja': translationsJa,
    'ru': translationsRu,
    'zh': translationsZh,
    'ar': translationsAr,
  };

  static const Map<String, List<String>> localizedSubjects = {
    'cs': localizedSubjectsCs,
    'de': localizedSubjectsDe,
    'en': localizedSubjectsEn,
    'es': localizedSubjectsEs,
    'fr': localizedSubjectsFr,
    'hi': localizedSubjectsHi,
    'ja': localizedSubjectsJa,
    'ru': localizedSubjectsRu,
    'zh': localizedSubjectsZh,
    'ar': localizedSubjectsAr,
  };
}
