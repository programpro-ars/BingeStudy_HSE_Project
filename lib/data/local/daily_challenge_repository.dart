import '../../core/services/progress/daily_challenge_service.dart';
import 'local_json_storage.dart';

/// Repository for persisting daily challenge data with HMAC integrity wrapping.
class DailyChallengeRepository extends LocalJsonStorage<DailyChallengesData> {
  DailyChallengeRepository()
      : super(
          fileName: 'binge_study_daily_challenges.json',
          useIntegrity: true,
        );

  @override
  DailyChallengesData get defaultValue => DailyChallengesData();

  @override
  DailyChallengesData? fromJson(Map<String, dynamic> json) {
    return DailyChallengesData.fromJson(json);
  }

  @override
  Map<String, dynamic> toJson(DailyChallengesData data) => data.toJson();
}
