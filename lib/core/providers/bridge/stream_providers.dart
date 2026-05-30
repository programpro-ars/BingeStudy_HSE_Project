import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'exam_providers.dart';

/// Roadmap progress update stream, filtered by roadmapId.
/// Emits the roadmapId string each time that roadmap's progress changes.
final roadmapProgressStreamProvider =
    StreamProvider.family<String, String>((ref, roadmapId) {
  final service = ref.read(roadmapProgressServiceProvider);
  return service.progressUpdatedStream
      .where((updatedId) => updatedId == roadmapId);
});
