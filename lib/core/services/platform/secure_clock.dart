/// Abstract interface for [SecureClock].
abstract class ISecureClock {
  DateTime now();
  bool get isVerified;
  bool get hasTimeAnomaly;
  Future<void> init(String? uid);
  void dispose();
}

/// Local MVP stub — Firestore-backed time offset has been removed.
/// Returns device UTC time unchanged.
class SecureClock implements ISecureClock {
  SecureClock();

  @override
  DateTime now() => DateTime.now().toUtc();

  @override
  bool get isVerified => true;

  @override
  bool get hasTimeAnomaly => false;

  @override
  Future<void> init(String? uid) async {}

  @override
  void dispose() {}
}
