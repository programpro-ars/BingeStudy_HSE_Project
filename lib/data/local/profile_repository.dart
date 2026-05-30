import 'local_json_storage.dart';

/// Data class for profile persistence state.
class ProfileData {
  final String? name;
  final String? lastName;
  final String? avatarId;
  final String? createdAt;

  const ProfileData({
    this.name,
    this.lastName,
    this.avatarId,
    this.createdAt,
  });
}

/// Repository for persisting user profile data (plain JSON, no integrity).
class ProfileRepository extends LocalJsonStorage<ProfileData> {
  ProfileRepository()
      : super(
          fileName: 'binge_study_profile.json',
          useIntegrity: false,
        );

  @override
  ProfileData get defaultValue => const ProfileData();

  @override
  ProfileData? fromJson(Map<String, dynamic> json) {
    return ProfileData(
      name: json['name'] as String?,
      lastName: json['lastName'] as String?,
      avatarId: json['avatarId'] as String?,
      createdAt: json['createdAt'] as String?,
    );
  }

  @override
  Map<String, dynamic> toJson(ProfileData data) => {
        'name': data.name,
        'lastName': data.lastName,
        'avatarId': data.avatarId,
        'createdAt': data.createdAt,
      };
}
