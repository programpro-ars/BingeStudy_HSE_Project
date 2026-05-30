part of 'srs_service.dart';

/// Query methods for [SRSService]: due cards, counts, forecasts, and lookups.
mixin _SRSQueryMixin on _SRSServiceBase {
  /// Get cards that are due for review.
  List<ReviewCard> getDueCards({String? examId, int limit = 50}) {
    final now = DateTime.now();

    // Check if cache is valid
    if (cachedDueCards != null &&
        cacheTimestamp != null &&
        cacheExamId == examId &&
        now.difference(cacheTimestamp!).compareTo(_SRSServiceBase.cacheTTL) < 0) {
      return cachedDueCards!.take(limit).toList();
    }

    final today = DateTime(now.year, now.month, now.day);

    var dueCards = cards.values.where((card) {
      if (card.suspended) return false;
      if (examId != null && card.examId != examId) return false;

      final reviewDate = DateTime(
        card.nextReviewDate.year,
        card.nextReviewDate.month,
        card.nextReviewDate.day,
      );
      return !reviewDate.isAfter(today);
    }).toList();

    // Sort: overdue first (oldest), then by ease factor (harder first)
    dueCards.sort((a, b) {
      final aDays = a.daysOverdue;
      final bDays = b.daysOverdue;

      if (aDays != bDays) {
        return bDays.compareTo(aDays); // More overdue first
      }
      return a.easeFactor.compareTo(b.easeFactor); // Lower ease first
    });

    // Cache the sorted results
    cachedDueCards = dueCards;
    cacheTimestamp = now;
    cacheExamId = examId;

    return dueCards.take(limit).toList();
  }

  /// Get the count of cards due for review.
  int getDueCount({String? examId}) {
    cachedDueCounts ??= {};
    if (cachedDueCounts!.containsKey(examId)) return cachedDueCounts![examId]!;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final count = cards.values.where((card) {
      if (card.suspended) return false;
      if (examId != null && card.examId != examId) return false;

      final reviewDate = DateTime(
        card.nextReviewDate.year,
        card.nextReviewDate.month,
        card.nextReviewDate.day,
      );
      return !reviewDate.isAfter(today);
    }).length;

    cachedDueCounts![examId] = count;
    return count;
  }

  /// Get the count of overdue cards (due date passed by at least 1 day).
  int getOverdueCount({String? examId}) {
    cachedOverdueCounts ??= {};
    if (cachedOverdueCounts!.containsKey(examId)) return cachedOverdueCounts![examId]!;

    final count = cards.values.where((card) {
      if (card.suspended) return false;
      if (examId != null && card.examId != examId) return false;
      return card.isOverdue;
    }).length;

    cachedOverdueCounts![examId] = count;
    return count;
  }

  /// Get cards for a specific exam.
  List<ReviewCard> getCardsForExam(String examId) {
    final ids = examIdIndex[examId];
    if (ids == null || ids.isEmpty) return [];
    return ids.map((id) => cards[id]).whereType<ReviewCard>().toList();
  }

  /// Get forecast of cards due in the next N days.
  Map<int, int> getForecast({int days = 7, String? examId}) {
    final forecast = <int, int>{};
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    for (int i = 0; i <= days; i++) {
      forecast[i] = 0;
    }

    for (final card in cards.values) {
      if (card.suspended) continue;
      if (examId != null && card.examId != examId) continue;

      final reviewDate = DateTime(
        card.nextReviewDate.year,
        card.nextReviewDate.month,
        card.nextReviewDate.day,
      );
      final daysDiff = reviewDate.difference(today).inDays;

      if (daysDiff < 0) {
        // Overdue, count as today
        forecast[0] = (forecast[0] ?? 0) + 1;
      } else if (daysDiff <= days) {
        forecast[daysDiff] = (forecast[daysDiff] ?? 0) + 1;
      }
    }

    return forecast;
  }
}
