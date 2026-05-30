import 'dart:math';
import '../entities/study_session_question.dart';

/// Selects question types for a study batch using engagement-maximizing
/// principles: randomized variance, weak-type boosting, momentum wave
/// ordering, and novelty spacing.
class EngagementTypeSelector {
  static final _random = Random();

  // Difficulty tiers for wave ordering
  static const _easyTypes = {QuestionType.multipleChoice, QuestionType.trueFalse};
  static const _mediumTypes = {QuestionType.fillInTheBlank, QuestionType.multipleAnswer};
  static const _hardTypes = {QuestionType.ordering, QuestionType.matching, QuestionType.written};

  /// Returns a list of [QuestionType] for the batch plus the distribution
  /// string to embed in the Gemini prompt.
  static ({List<QuestionType> types, String distributionString}) selectTypes({
    required int count,
    required String difficulty,
    List<QuestionType> weakQuestionTypes = const [],
  }) {
    // 1. Base ratios per difficulty (all types have minimum presence)
    var ratios = switch (difficulty) {
      'Warmup'   => const _Ratios(tf: 0.10, ma: 0.03, fib: 0.08, order: 0.08, match: 0.08, written: 0.02),
      'Beginner' => const _Ratios(tf: 0.06, ma: 0.05, fib: 0.08, order: 0.08, match: 0.08, written: 0.02),
      'Advanced' => const _Ratios(tf: 0.03, ma: 0.05, fib: 0.08, order: 0.10, match: 0.10, written: 0.03),
      'Expert'   => const _Ratios(tf: 0.03, ma: 0.05, fib: 0.08, order: 0.10, match: 0.10, written: 0.03),
      _          => const _Ratios(tf: 0.05, ma: 0.05, fib: 0.08, order: 0.10, match: 0.10, written: 0.02),
    };

    // 2. Randomized variance: ±15% jitter so no two batches feel identical
    ratios = ratios.jitter(0.15);

    // 3. Weak type boost (+0.10 each)
    if (weakQuestionTypes.isNotEmpty) {
      ratios = ratios.boostWeak(weakQuestionTypes);
    }

    // Trivial case: 1 question is always MC
    if (count == 1) {
      return (
        types: [QuestionType.multipleChoice],
        distributionString: '1MC(4opts,1correct)',
      );
    }

    // For small batches (2-5), use weighted random sampling instead of
    // ratio-based allocation which floors most types to 0.
    if (count <= 5) {
      final types = _weightedRandomSample(ratios, count, maxPerType: 2);
      final counts = <QuestionType, int>{};
      for (final t in types) {
        counts[t] = (counts[t] ?? 0) + 1;
      }
      // Ensure MC fills any remainder
      final nonMcTotal = counts.entries
          .where((e) => e.key != QuestionType.multipleChoice)
          .fold(0, (s, e) => s + e.value);
      final mcCount = count - nonMcTotal;
      if (mcCount > 0) counts[QuestionType.multipleChoice] = mcCount;
      return (types: types, distributionString: _buildDistributionString(counts));
    }

    // 4. Compute counts with minimum guarantee
    final counts = ratios.toCounts(count);

    // 5. Build the distribution string for the Gemini prompt
    final distributionString = _buildDistributionString(counts);

    // 6. Expand counts into a flat list of types
    final typeList = <QuestionType>[];
    counts.forEach((type, c) {
      for (int i = 0; i < c; i++) {
        typeList.add(type);
      }
    });

    // 7. Wave ordering for engagement momentum
    final ordered = _waveOrder(typeList, difficulty);

    // 8. Novelty spacing: no same type within gap of 2
    final spaced = _enforceSpacing(ordered, minGap: 2);

    return (types: spaced, distributionString: distributionString);
  }

  /// Weighted random sampling for small batches. Picks [count] types from the
  /// full distribution, allowing at most [maxPerType] of any single type.
  /// MC is used as the default/filler type.
  static List<QuestionType> _weightedRandomSample(
    _Ratios ratios,
    int count, {
    int maxPerType = 2,
  }) {
    final allTypes = <QuestionType, double>{
      QuestionType.multipleChoice: 1.0 - (ratios.tf + ratios.ma + ratios.fib + ratios.order + ratios.match + ratios.written).clamp(0.0, 0.50),
      ...ratios.toMap(),
    };

    final result = <QuestionType>[];
    final typeCounts = <QuestionType, int>{};

    for (int i = 0; i < count; i++) {
      // Build eligible entries (exclude types at maxPerType)
      final eligible = allTypes.entries
          .where((e) => (typeCounts[e.key] ?? 0) < maxPerType)
          .toList();
      if (eligible.isEmpty) break;

      final totalWeight = eligible.fold(0.0, (s, e) => s + e.value);
      var roll = _random.nextDouble() * totalWeight;
      QuestionType picked = eligible.last.key;
      for (final entry in eligible) {
        roll -= entry.value;
        if (roll <= 0) {
          picked = entry.key;
          break;
        }
      }
      result.add(picked);
      typeCounts[picked] = (typeCounts[picked] ?? 0) + 1;
    }

    return result;
  }

  /// Arrange types in a momentum wave:
  /// warm start → medium → peak challenge → medium → finish strong
  static List<QuestionType> _waveOrder(List<QuestionType> types, String difficulty) {
    final easy = types.where((t) => _easyTypes.contains(t)).toList()..shuffle(_random);
    final medium = types.where((t) => _mediumTypes.contains(t)).toList()..shuffle(_random);
    final hard = types.where((t) => _hardTypes.contains(t)).toList()..shuffle(_random);

    // Expert: skip warm start, go straight to mixed
    if (difficulty == 'Expert') {
      final all = [...easy, ...medium, ...hard]..shuffle(_random);
      return all;
    }

    final total = types.length;
    // Zone boundaries (fractional positions)
    final warmEnd = (total * 0.15).round().clamp(0, easy.length);
    final finishStart = (total * 0.15).round().clamp(0, easy.length - warmEnd);

    // Split easy into warm-start and finish-strong
    final warmStart = easy.sublist(0, warmEnd);
    final finishStrong = easy.sublist(warmEnd, warmEnd + finishStart);
    final remainingEasy = easy.sublist(warmEnd + finishStart);

    // Split medium roughly in half for ramp-up and cool-down
    final halfMed = (medium.length / 2).ceil();
    final rampUp = medium.sublist(0, halfMed);
    final coolDown = medium.sublist(halfMed);

    // Middle: all hard + any remaining easy, shuffled
    final middle = [...hard, ...remainingEasy]..shuffle(_random);

    return [
      ...warmStart,
      ...rampUp,
      ...middle,
      ...coolDown,
      ...finishStrong,
    ];
  }

  /// Enforces minimum gap between same-type questions via swapping.
  static List<QuestionType> _enforceSpacing(List<QuestionType> types, {int minGap = 2}) {
    final result = List<QuestionType>.from(types);
    for (int i = 1; i < result.length; i++) {
      if (i < minGap) {
        // Check all previous positions within gap
        bool tooClose = false;
        for (int j = max(0, i - minGap + 1); j < i; j++) {
          if (result[j] == result[i]) {
            tooClose = true;
            break;
          }
        }
        if (!tooClose) continue;
      } else {
        bool tooClose = false;
        for (int j = i - minGap + 1; j < i; j++) {
          if (result[j] == result[i]) {
            tooClose = true;
            break;
          }
        }
        if (!tooClose) continue;
      }

      // Find a swap candidate further ahead
      for (int k = i + 1; k < result.length; k++) {
        if (result[k] != result[i]) {
          // Check the swap won't create a new violation at position k
          bool okAtK = true;
          for (int j = max(0, k - minGap + 1); j < k; j++) {
            if (result[j] == result[i]) {
              okAtK = false;
              break;
            }
          }
          if (okAtK) {
            final temp = result[i];
            result[i] = result[k];
            result[k] = temp;
            break;
          }
        }
      }
    }
    return result;
  }

  static String _buildDistributionString(Map<QuestionType, int> counts) {
    return [
      '${counts[QuestionType.multipleChoice] ?? 0}MC(4opts,1correct)',
      if ((counts[QuestionType.trueFalse] ?? 0) > 0)
        '${counts[QuestionType.trueFalse]}TF(true_false,statement)',
      if ((counts[QuestionType.multipleAnswer] ?? 0) > 0)
        '${counts[QuestionType.multipleAnswer]}MA(4-5opts,2-3correct)',
      if ((counts[QuestionType.fillInTheBlank] ?? 0) > 0)
        '${counts[QuestionType.fillInTheBlank]}FIB(fill_in_blank,sentence_with___,4opts,1correct)',
      if ((counts[QuestionType.ordering] ?? 0) > 0)
        '${counts[QuestionType.ordering]}Order(ordering,4-6items)',
      if ((counts[QuestionType.matching] ?? 0) > 0)
        '${counts[QuestionType.matching]}Match(matching,3-5pairs)',
      if ((counts[QuestionType.written] ?? 0) > 0)
        '${counts[QuestionType.written]}written(1-5words)',
    ].join(', ');
  }
}

/// Internal helper holding non-MC ratios. MC is always the remainder.
class _Ratios {
  final double tf, ma, fib, order, match, written;

  const _Ratios({
    required this.tf,
    required this.ma,
    required this.fib,
    required this.order,
    required this.match,
    required this.written,
  });

  /// Add ±[amplitude] random jitter to each ratio (clamped to [0.02, 0.40]).
  _Ratios jitter(double amplitude) {
    double j(double base) {
      final delta = (Random().nextDouble() * 2 - 1) * amplitude * base;
      return (base + delta).clamp(0.02, 0.20);
    }
    return _Ratios(
      tf: j(tf), ma: j(ma), fib: j(fib),
      order: j(order), match: j(match), written: j(written),
    );
  }

  /// Boost weak types by +0.15, then normalize so non-MC ≤ 0.50.
  _Ratios boostWeak(List<QuestionType> weakTypes) {
    var m = toMap();
    const boost = 0.15;
    for (final t in weakTypes) {
      if (m.containsKey(t)) {
        m[t] = m[t]! + boost;
      }
    }
    final total = m.values.fold(0.0, (s, v) => s + v);
    if (total > 0.50) {
      final scale = 0.50 / total;
      m = m.map((k, v) => MapEntry(k, v * scale));
    }
    return _Ratios(
      tf: m[QuestionType.trueFalse]!,
      ma: m[QuestionType.multipleAnswer]!,
      fib: m[QuestionType.fillInTheBlank]!,
      order: m[QuestionType.ordering]!,
      match: m[QuestionType.matching]!,
      written: m[QuestionType.written]!,
    );
  }

  Map<QuestionType, double> toMap() => {
    QuestionType.trueFalse: tf,
    QuestionType.multipleAnswer: ma,
    QuestionType.fillInTheBlank: fib,
    QuestionType.ordering: order,
    QuestionType.matching: match,
    QuestionType.written: written,
  };

  /// Convert ratios to integer counts. Guarantees every type gets at least 1
  /// when batch size ≥ 7 (one per type). Total always equals [count].
  Map<QuestionType, int> toCounts(int count) {
    final m = toMap();
    final counts = <QuestionType, int>{};
    for (final e in m.entries) {
      counts[e.key] = (count * e.value).floor();
    }

    // Minimum guarantee: if batch ≥ 7, every non-MC type gets at least 1
    if (count >= 7) {
      for (final type in m.keys) {
        if (counts[type] == 0 && type != QuestionType.written) {
          counts[type] = 1;
        }
      }
    }

    // Ensure non-MC total leaves room for at least 1 MC
    var nonMcTotal = counts.values.fold(0, (s, v) => s + v);
    while (nonMcTotal >= count) {
      // Trim from the type with the highest count
      final maxType = counts.entries
          .reduce((a, b) => a.value >= b.value ? a : b)
          .key;
      counts[maxType] = counts[maxType]! - 1;
      nonMcTotal--;
    }

    counts[QuestionType.multipleChoice] = count - nonMcTotal;
    return counts;
  }
}
