import 'package:freezed_annotation/freezed_annotation.dart';

import 'roadmap_parsing.dart';

part 'roadmap.freezed.dart';

/// Represents a study roadmap with sections and subtopics.
/// Roadmaps are structured learning paths for specific subjects.
@Freezed(equal: false, toJson: false, fromJson: false)
abstract class Roadmap with _$Roadmap {
  const Roadmap._();

  const factory Roadmap({
    required String id,
    required String name,
    required String description,
    required String category,
    required String iconEmoji,
    String? iconImage,
    required List<RoadmapSection> sections,
    required int estimatedHours,
    required String difficulty,
    @Default([]) List<String> tags,
    @Default(0) int manifestSectionCount,
    @Default(0) int manifestSubtopicCount,
  }) = _Roadmap;

  /// Number of sections (uses loaded data if available, otherwise manifest count).
  int get sectionCount =>
      sections.isNotEmpty ? sections.length : manifestSectionCount;

  /// Total number of subtopics across all sections.
  int get totalSubtopics => sections.isNotEmpty
      ? sections.fold(0, (sum, s) => sum + s.subtopics.length)
      : manifestSubtopicCount;

  /// Whether full section/subtopic data has been loaded.
  bool get isFullyLoaded => sections.isNotEmpty;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'category': category,
        'iconEmoji': iconEmoji,
        if (iconImage != null) 'iconImage': iconImage,
        'sections': sections.map((s) => s.toJson()).toList(),
        'estimatedHours': estimatedHours,
        'difficulty': difficulty,
        'tags': tags,
      };

  /// Parse a roadmap from JSON with embedded translations.
  factory Roadmap.fromJson(Map<String, dynamic> json,
      [String languageCode = 'en']) {
    final translations = json['translations'] as Map<String, dynamic>?;

    String name;
    String description;

    if (translations != null) {
      name = getTranslated(translations, 'name', languageCode,
          fallback: json['id'] as String? ?? 'Unknown');
      description = getTranslated(translations, 'description', languageCode,
          fallback: '');
    } else {
      name = validateString(json['name'] as String?, 'name', maxNameLength);
      description = validateString(
          json['description'] as String?, 'description', maxDescriptionLength,
          required: false);
    }

    final sectionsJson = json['sections'] as List? ?? [];
    final sections = sectionsJson
        .take(maxSectionCount)
        .map((s) =>
            RoadmapSection.fromJson(s as Map<String, dynamic>, languageCode))
        .toList();

    final tagsJson = json['tags'] as List? ?? [];
    final tags = tagsJson
        .take(maxTagCount)
        .map((t) => validateString(t as String?, 'tag', maxTagLength,
            required: false))
        .where((t) => t.isNotEmpty)
        .toList();

    final validatedDifficulty = validateString(
        json['difficulty'] as String?, 'difficulty', 50,
        required: false);

    return Roadmap(
      id: validateString(json['id'] as String?, 'id', maxIdLength),
      name: name,
      description: description,
      category: validateString(
          json['category'] as String?, 'category', maxNameLength),
      iconEmoji: (json['iconEmoji'] as String?)?.isNotEmpty == true
          ? json['iconEmoji'] as String
          : '📚',
      iconImage: json['iconImage'] as String?,
      sections: sections,
      estimatedHours: (json['estimatedHours'] as int?)?.clamp(1, 1000) ?? 10,
      difficulty:
          validatedDifficulty.isNotEmpty ? validatedDifficulty : 'Intermediate',
      tags: tags,
      manifestSectionCount: sections.length,
      manifestSubtopicCount:
          sections.fold(0, (sum, s) => sum + s.subtopics.length),
    );
  }

  /// Create a lightweight Roadmap from manifest entry data (no sections).
  factory Roadmap.fromManifestJson(Map<String, dynamic> json,
      [String languageCode = 'en']) {
    final translations = json['translations'] as Map<String, dynamic>?;

    String name;
    String description;

    if (translations != null) {
      name = getTranslated(translations, 'name', languageCode,
          fallback: json['id'] as String? ?? 'Unknown');
      description = getTranslated(translations, 'description', languageCode,
          fallback: '');
    } else {
      name = validateString(json['name'] as String?, 'name', maxNameLength);
      description = validateString(
          json['description'] as String?, 'description', maxDescriptionLength,
          required: false);
    }

    final tagsJson = json['tags'] as List? ?? [];
    final tags = tagsJson
        .take(maxTagCount)
        .map((t) => validateString(t as String?, 'tag', maxTagLength,
            required: false))
        .where((t) => t.isNotEmpty)
        .toList();

    final validatedDifficulty = validateString(
        json['difficulty'] as String?, 'difficulty', 50,
        required: false);

    return Roadmap(
      id: validateString(json['id'] as String?, 'id', maxIdLength),
      name: name,
      description: description,
      category: validateString(
          json['category'] as String?, 'category', maxNameLength),
      iconEmoji: (json['iconEmoji'] as String?)?.isNotEmpty == true
          ? json['iconEmoji'] as String
          : '📚',
      iconImage: json['iconImage'] as String?,
      sections: const [],
      estimatedHours: (json['estimatedHours'] as int?)?.clamp(1, 1000) ?? 10,
      difficulty:
          validatedDifficulty.isNotEmpty ? validatedDifficulty : 'Intermediate',
      tags: tags,
      manifestSectionCount: (json['sectionCount'] as int?) ?? 0,
      manifestSubtopicCount: (json['subtopicCount'] as int?) ?? 0,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Roadmap && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Represents a section within a roadmap.
@Freezed(equal: false, toJson: false, fromJson: false)
abstract class RoadmapSection with _$RoadmapSection {
  const RoadmapSection._();

  const factory RoadmapSection({
    required String id,
    required String name,
    required String description,
    required int orderIndex,
    required List<RoadmapSubtopic> subtopics,
  }) = _RoadmapSection;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'orderIndex': orderIndex,
        'subtopics': subtopics.map((s) => s.toJson()).toList(),
      };

  factory RoadmapSection.fromJson(Map<String, dynamic> json,
      [String languageCode = 'en']) {
    final translations = json['translations'] as Map<String, dynamic>?;

    String name;
    String description;

    if (translations != null) {
      name = getTranslated(translations, 'name', languageCode,
          fallback: json['id'] as String? ?? 'Section');
      description = getTranslated(translations, 'description', languageCode,
          fallback: '');
    } else {
      name = validateString(
          json['name'] as String?, 'section.name', maxNameLength);
      description = validateString(json['description'] as String?,
          'section.description', maxDescriptionLength,
          required: false);
    }

    final subtopicsJson = json['subtopics'] as List? ?? [];
    final subtopics = subtopicsJson
        .take(maxSubtopicCount)
        .map((s) =>
            RoadmapSubtopic.fromJson(s as Map<String, dynamic>, languageCode))
        .toList();

    return RoadmapSection(
      id: validateString(json['id'] as String?, 'section.id', maxIdLength),
      name: name,
      description: description,
      orderIndex: (json['orderIndex'] as int?)?.clamp(0, 1000) ?? 0,
      subtopics: subtopics,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RoadmapSection &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Represents a subtopic within a section.
@Freezed(equal: false, toJson: false, fromJson: false)
abstract class RoadmapSubtopic with _$RoadmapSubtopic {
  const RoadmapSubtopic._();

  const factory RoadmapSubtopic({
    required String id,
    required String name,
    required String description,
    required int orderIndex,
    @Default([]) List<String> keyConcepts,
    @Default(15) int estimatedMinutes,
  }) = _RoadmapSubtopic;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'orderIndex': orderIndex,
        'keyConcepts': keyConcepts,
        'estimatedMinutes': estimatedMinutes,
      };

  factory RoadmapSubtopic.fromJson(Map<String, dynamic> json,
      [String languageCode = 'en']) {
    final translations = json['translations'] as Map<String, dynamic>?;

    String name;
    String description;

    if (translations != null) {
      name = getTranslated(translations, 'name', languageCode,
          fallback: json['id'] as String? ?? 'Topic');
      description = getTranslated(translations, 'description', languageCode,
          fallback: '');
    } else {
      name = validateString(
          json['name'] as String?, 'subtopic.name', maxNameLength);
      description = validateString(json['description'] as String?,
          'subtopic.description', maxDescriptionLength,
          required: false);
    }

    // Read keyConcepts from translations (language-aware), fall back to top-level (English)
    final translatedConcepts =
        getTranslatedList(translations, 'keyConcepts', languageCode);
    final conceptsJson = translatedConcepts.isNotEmpty
        ? translatedConcepts
        : (json['keyConcepts'] as List? ?? []).whereType<String>().toList();
    final keyConcepts = conceptsJson
        .take(maxKeyConceptCount)
        .map((c) => validateString(c, 'keyConcept', maxNameLength,
            required: false))
        .where((c) => c.isNotEmpty)
        .toList();

    return RoadmapSubtopic(
      id: validateString(json['id'] as String?, 'subtopic.id', maxIdLength),
      name: name,
      description: description,
      orderIndex: (json['orderIndex'] as int?)?.clamp(0, 1000) ?? 0,
      keyConcepts: keyConcepts,
      estimatedMinutes:
          (json['estimatedMinutes'] as int?)?.clamp(1, 500) ?? 15,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RoadmapSubtopic &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Context passed to LearnPage when studying from a roadmap.
@freezed
abstract class RoadmapStudyContext with _$RoadmapStudyContext {
  const factory RoadmapStudyContext({
    required String roadmapId,
    required String sectionId,
    required String subtopicId,
    required String subtopicName,
    required String category,
    @Default([]) List<String> keyConcepts,
    @Default('') String subtopicDescription,
    @Default('') String sectionName,
  }) = _RoadmapStudyContext;
}

/// Lightweight manifest entry for roadmap list views.
@Freezed(equal: false, toJson: false, fromJson: false)
abstract class RoadmapManifestEntry with _$RoadmapManifestEntry {
  const RoadmapManifestEntry._();

  const factory RoadmapManifestEntry({
    required String id,
    required String name,
    required String description,
    required String category,
    required String iconEmoji,
    String? iconImage,
    required int estimatedHours,
    required String difficulty,
    required List<String> tags,
    required int sectionCount,
    required int subtopicCount,
  }) = _RoadmapManifestEntry;

  factory RoadmapManifestEntry.fromJson(Map<String, dynamic> json,
      [String languageCode = 'en']) {
    final translations = json['translations'] as Map<String, dynamic>?;

    String name;
    String description;

    if (translations != null) {
      name = getTranslated(translations, 'name', languageCode,
          fallback: json['id'] as String? ?? 'Unknown');
      description = getTranslated(translations, 'description', languageCode,
          fallback: '');
    } else {
      name = validateString(json['name'] as String?, 'name', maxNameLength);
      description = validateString(
          json['description'] as String?, 'description', maxDescriptionLength,
          required: false);
    }

    final tagsJson = json['tags'] as List? ?? [];
    final tags = tagsJson
        .take(maxTagCount)
        .map((t) => validateString(t as String?, 'tag', maxTagLength,
            required: false))
        .where((t) => t.isNotEmpty)
        .toList();

    final validatedDifficulty = validateString(
        json['difficulty'] as String?, 'difficulty', 50,
        required: false);

    return RoadmapManifestEntry(
      id: validateString(json['id'] as String?, 'id', maxIdLength),
      name: name,
      description: description,
      category: validateString(
          json['category'] as String?, 'category', maxNameLength),
      iconEmoji: (json['iconEmoji'] as String?)?.isNotEmpty == true
          ? json['iconEmoji'] as String
          : '📚',
      iconImage: json['iconImage'] as String?,
      estimatedHours: (json['estimatedHours'] as int?)?.clamp(1, 1000) ?? 10,
      difficulty:
          validatedDifficulty.isNotEmpty ? validatedDifficulty : 'Intermediate',
      tags: tags,
      sectionCount: (json['sectionCount'] as int?) ?? 0,
      subtopicCount: (json['subtopicCount'] as int?) ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'category': category,
        'iconEmoji': iconEmoji,
        if (iconImage != null) 'iconImage': iconImage,
        'estimatedHours': estimatedHours,
        'difficulty': difficulty,
        'tags': tags,
        'sectionCount': sectionCount,
        'subtopicCount': subtopicCount,
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RoadmapManifestEntry &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
