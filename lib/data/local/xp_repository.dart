import '../../core/services/progress/xp_service.dart';
import 'local_json_storage.dart';

/// Repository for persisting [UserXPData] with HMAC integrity wrapping.
class XPRepository extends LocalJsonStorage<UserXPData> {
  XPRepository()
      : super(
          fileName: 'binge_study_xp.json',
          useIntegrity: true,
        );

  @override
  UserXPData get defaultValue => UserXPData();

  @override
  UserXPData? fromJson(Map<String, dynamic> json) {
    return UserXPData.fromJson(json);
  }

  @override
  Map<String, dynamic> toJson(UserXPData data) => {
        ...data.toJson(),
        'version': 1,
      };
}
