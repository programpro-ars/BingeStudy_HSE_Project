import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/exam/gemini_cache_service.dart';

final geminiCacheServiceProvider =
    Provider<IGeminiCacheService>((ref) => GeminiCacheService());
