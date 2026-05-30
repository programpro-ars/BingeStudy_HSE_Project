part of 'srs_service.dart';

/// Cloud sync methods for [SRSService]: merge, replace, and dirty tracking.
mixin _SRSCloudSyncMixin on _SRSServiceBase {
  /// Merge cards from cloud. Union merge: new cards added,
  /// existing cards updated if cloud version is newer (by updatedAt).
  /// Serialized via the shared mutation lock to prevent concurrent
  /// modifications with processAnswer/recordReview/etc.
  Future<void> mergeFromCloud(Map<String, Map<String, dynamic>> cloudCards) async {
    await (this as SRSService).init();

    final release = await _acquireMutationLock();
    try {
      bool changed = false;

      for (final entry in cloudCards.entries) {
        try {
          final cloudCard = ReviewCard.fromJson(entry.value);
          final localCard = cards[entry.key];

          if (localCard == null) {
            // New card from cloud — add it
            cards[entry.key] = cloudCard;
            hashToIdIndex[cloudCard.questionHash] = entry.key;
            if (cloudCard.examId != null) {
              examIdIndex.putIfAbsent(cloudCard.examId!, () => {}).add(entry.key);
            }
            changed = true;
          } else {
            // Both exist — keep the one with more recent updatedAt
            if (cloudCard.updatedAt.isAfter(localCard.updatedAt)) {
              if (localCard.examId != null) examIdIndex[localCard.examId]?.remove(entry.key);
              cards[entry.key] = cloudCard;
              if (cloudCard.examId != null) {
                examIdIndex.putIfAbsent(cloudCard.examId!, () => {}).add(entry.key);
              }
              changed = true;
            }
          }
        } catch (e) {
          logger.warning('Failed to merge cloud card: ${entry.key}',
              tag: 'SRSService', error: e);
        }
      }

      if (changed) {
        trimCardsIfNeeded();
        persistence.isDirty = true;
        invalidateDueCardsCache();
        scheduleSave();
      }
    } finally {
      release();
    }
  }

  /// Replace all local cards with cloud cards (cloud is source of truth).
  /// Serialized via the shared mutation lock.
  Future<void> replaceFromCloud(
      Map<String, Map<String, dynamic>> cloudCards) async {
    await (this as SRSService).init();

    final release = await _acquireMutationLock();
    try {
      cards.clear();
      hashToIdIndex.clear();
      examIdIndex.clear();

      for (final entry in cloudCards.entries) {
        try {
          final card = ReviewCard.fromJson(entry.value);
          cards[entry.key] = card;
          hashToIdIndex[card.questionHash] = entry.key;
          if (card.examId != null) {
            examIdIndex.putIfAbsent(card.examId!, () => {}).add(entry.key);
          }
        } catch (e) {
          logger.warning('Failed to load cloud card: ${entry.key}',
              tag: 'SRSService', error: e);
        }
      }

      trimCardsIfNeeded();
      persistence.isDirty = true;
      invalidateDueCardsCache();
      dirtyIds.clear();
      deletedIds.clear();
      scheduleSave();
    } finally {
      release();
    }
  }
}
