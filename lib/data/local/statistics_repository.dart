import '../../core/services/progress/statistics_service.dart';
import 'local_json_storage.dart';

/// Repository for persisting [UserStatistics] with HMAC integrity wrapping.
class StatisticsRepository extends LocalJsonStorage<UserStatistics> {
  StatisticsRepository()
      : super(
          fileName: 'binge_study_stats.json',
          useIntegrity: true,
        );

  @override
  UserStatistics get defaultValue => UserStatistics();

  @override
  UserStatistics? fromJson(Map<String, dynamic> json) {
    return UserStatistics.fromJson(json);
  }

  @override
  Map<String, dynamic> toJson(UserStatistics data) => {
        ...data.toJson(),
        'version': 1,
      };
}
