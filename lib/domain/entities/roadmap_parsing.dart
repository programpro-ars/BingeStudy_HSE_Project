/// Maximum lengths for roadmap fields to prevent resource exhaustion.
const int maxIdLength = 100;
const int maxNameLength = 200;
const int maxDescriptionLength = 2000;
const int maxTagLength = 100;
const int maxTagCount = 50;
const int maxSectionCount = 100;
const int maxSubtopicCount = 100;
const int maxKeyConceptCount = 50;

/// Validates and truncates a string field.
String validateString(String? value, String fieldName, int maxLength,
    {bool required = true}) {
  if (value == null || value.isEmpty) {
    if (required) throw FormatException('Missing required field: $fieldName');
    return '';
  }
  if (value.length > maxLength) {
    return value.substring(0, maxLength);
  }
  return value;
}

/// Gets a translated string from a translations map, with fallback to English.
String getTranslated(
    Map<String, dynamic>? translations, String field, String languageCode,
    {String fallback = ''}) {
  if (translations == null) return fallback;

  final langData = translations[languageCode] as Map<String, dynamic>?;
  if (langData != null && langData[field] != null) {
    return langData[field].toString();
  }

  final enData = translations['en'] as Map<String, dynamic>?;
  if (enData != null && enData[field] != null) {
    return enData[field].toString();
  }

  return fallback;
}

/// Gets a translated list from a translations map, with fallback to English.
List<String> getTranslatedList(
    Map<String, dynamic>? translations, String field, String languageCode) {
  if (translations == null) return const [];

  final langData = translations[languageCode] as Map<String, dynamic>?;
  if (langData != null && langData[field] is List) {
    return (langData[field] as List).whereType<String>().toList();
  }

  final enData = translations['en'] as Map<String, dynamic>?;
  if (enData != null && enData[field] is List) {
    return (enData[field] as List).whereType<String>().toList();
  }

  return const [];
}
