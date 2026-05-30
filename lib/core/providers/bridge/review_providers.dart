import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/review/srs_service.dart';

// ═══════════════════════════════════════════════════════════════════
// Review — SRS service
// ═══════════════════════════════════════════════════════════════════

final srsServiceProvider =
    Provider<ISRSService>((ref) => SRSService());
