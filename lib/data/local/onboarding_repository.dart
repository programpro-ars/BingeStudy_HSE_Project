import 'local_json_storage.dart';

/// Data class for onboarding persistence state.
class OnboardingData {
  final bool completed;

  const OnboardingData({this.completed = false});
}

/// Repository for persisting onboarding state (plain JSON, no integrity).
class OnboardingRepository extends LocalJsonStorage<OnboardingData> {
  OnboardingRepository()
      : super(
          fileName: 'binge_study_onboarding.json',
          useIntegrity: false,
        );

  @override
  OnboardingData get defaultValue => const OnboardingData();

  @override
  OnboardingData? fromJson(Map<String, dynamic> json) {
    return OnboardingData(
      completed: json['completed'] as bool? ?? false,
    );
  }

  @override
  Map<String, dynamic> toJson(OnboardingData data) => {
        'completed': data.completed,
      };
}
