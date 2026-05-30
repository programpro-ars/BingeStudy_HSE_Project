import 'dart:async';

import '../../../data/local/profile_repository.dart';
import '../exam/content_filter_service.dart';
class UserProfile {
  String? name;
  String? lastName;
  String? avatarId;
  DateTime? createdAt;

  UserProfile({
    this.name,
    this.lastName,
    this.avatarId,
    this.createdAt,
  });

  bool get hasProfile => name != null && name!.isNotEmpty;
  bool get hasAvatar => avatarId != null && avatarId!.isNotEmpty;

  /// Returns the full name (first name + last name)
  String get fullName {
    final first = name ?? '';
    final last = lastName ?? '';
    return '$first $last'.trim();
  }

  /// Returns display name (full name if available, otherwise just first name)
  String get displayName {
    if (fullName.isNotEmpty) return fullName;
    return 'Student';
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'lastName': lastName,
        'avatarId': avatarId,
        'createdAt': createdAt?.toIso8601String(),
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        name: json['name'],
        lastName: json['lastName'],
        avatarId: json['avatarId'],
        createdAt: json['createdAt'] != null
            ? DateTime.tryParse(json['createdAt'])
            : null,
      );
}

abstract class IProfileService {
  void Function()? get onDataChanged;
  set onDataChanged(void Function()? callback);

  UserProfile get profile;
  String? get name;
  String? get lastName;
  String? get avatarId;
  String get fullName;
  String get displayName;
  bool get hasProfile;
  bool get hasAvatar;

  Future<void> setName(String name);
  Future<void> setLastName(String lastName);
  Future<void> setAvatar(String avatarId);
  Future<void> clearAvatar();
  Future<void> loadFromCloud(Map<String, dynamic> json);

  // Lifecycle
  Future<void> init();
}

class ProfileService implements IProfileService {
  final ProfileRepository _repository;
  UserProfile? _profile;
  bool _initialized = false;
  Completer<void>? _initCompleter;

  /// Callback for cloud sync — called after every local save.
  @override
  void Function()? onDataChanged;

  ProfileService({ProfileRepository? repository})
      : _repository = repository ?? ProfileRepository() {
    _repository.onDataChanged = () => onDataChanged?.call();
  }

  @override
  Future<void> init() async {
    if (_initialized) return;

    final existing = _initCompleter;
    if (existing != null) {
      await existing.future;
      return;
    }

    final completer = Completer<void>();
    _initCompleter = completer;

    try {
      final data = await _repository.load();
      _profile = _profileFromData(data);
      _initialized = true;
      completer.complete();
    } catch (e) {
      completer.completeError(e);
      _initCompleter = null;
      rethrow;
    }
  }

  @override
  UserProfile get profile {
    assert(_initialized, 'ProfileService.profile accessed before init()');
    return _profile ?? UserProfile();
  }

  @override
  String? get name => profile.name;
  @override
  String? get lastName => profile.lastName;
  @override
  String? get avatarId => profile.avatarId;
  @override
  String get fullName => profile.fullName;
  @override
  String get displayName => profile.displayName;
  @override
  bool get hasProfile => profile.hasProfile;
  @override
  bool get hasAvatar => profile.hasAvatar;

  /// Maximum allowed name length
  static const int maxNameLength = 50;

  @override
  Future<void> setName(String name) async {
    await init();
    final currentProfile = _profile;
    if (currentProfile == null) return;

    // Enforce max length
    var trimmedName = name.trim();
    if (trimmedName.length > maxNameLength) {
      trimmedName = trimmedName.substring(0, maxNameLength);
    }

    // Block offensive display names (13+ compliance)
    if (ContentFilterService.containsProfanity(trimmedName)) {
      throw ArgumentError('profanity_detected');
    }

    currentProfile.name = trimmedName;
    currentProfile.createdAt ??= DateTime.now();
    await _saveProfile();
  }

  @override
  Future<void> setLastName(String lastName) async {
    await init();
    final currentProfile = _profile;
    if (currentProfile == null) return;

    // Enforce max length
    var trimmedName = lastName.trim();
    if (trimmedName.length > maxNameLength) {
      trimmedName = trimmedName.substring(0, maxNameLength);
    }

    // Block offensive display names (13+ compliance)
    if (ContentFilterService.containsProfanity(trimmedName)) {
      throw ArgumentError('profanity_detected');
    }

    currentProfile.lastName = trimmedName;
    currentProfile.createdAt ??= DateTime.now();
    await _saveProfile();
  }

  @override
  Future<void> setAvatar(String avatarId) async {
    await init();
    final currentProfile = _profile;
    if (currentProfile == null) return;

    currentProfile.avatarId = avatarId;
    currentProfile.createdAt ??= DateTime.now();
    await _saveProfile();
  }

  @override
  Future<void> clearAvatar() async {
    await init();
    final currentProfile = _profile;
    if (currentProfile == null) return;

    currentProfile.avatarId = null;
    await _saveProfile();
  }

  /// Load profile data from cloud sync.
  /// Cloud profile overrides local profile (authoritative source).
  @override
  Future<void> loadFromCloud(Map<String, dynamic> json) async {
    await init();
    final cloud = UserProfile.fromJson(json);
    _profile = cloud;
    await _saveProfile();
  }

  Future<void> _saveProfile() async {
    if (_profile == null) return;
    await _repository.save(_dataFromProfile(_profile!));
  }

  static UserProfile _profileFromData(ProfileData data) => UserProfile(
        name: data.name,
        lastName: data.lastName,
        avatarId: data.avatarId,
        createdAt:
            data.createdAt != null ? DateTime.tryParse(data.createdAt!) : null,
      );

  static ProfileData _dataFromProfile(UserProfile profile) => ProfileData(
        name: profile.name,
        lastName: profile.lastName,
        avatarId: profile.avatarId,
        createdAt: profile.createdAt?.toIso8601String(),
      );
}
