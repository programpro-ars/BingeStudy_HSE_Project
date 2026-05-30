/// Pre-computed display data for [ExamCard].
///
/// Computed once in the parent widget to avoid redundant service calls
/// during rebuilds and animations.
class ExamCardData {
  final double preparedness;
  final Map<String, double> subtopicPreparedness;
  final int srsDueCount;
  final int srsOverdueCount;
  final int srsTotalCards;

  const ExamCardData({
    required this.preparedness,
    required this.subtopicPreparedness,
    required this.srsDueCount,
    required this.srsOverdueCount,
    required this.srsTotalCards,
  });
}
