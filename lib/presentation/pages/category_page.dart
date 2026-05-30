import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_router.dart';
import '../../core/app_theme.dart';
import '../../core/providers/bridge_providers.dart';
import '../../core/providers/settings_provider.dart';
import '../widgets/cards/roadmap_card.dart';
/// Dedicated page showing all roadmaps for a single category.
class CategoryPage extends ConsumerWidget {
  final String category;

  const CategoryPage({
    super.key,
    required this.category,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(settingsProvider.select((s) => s.language));
    final sn = ref.read(settingsProvider.notifier);
    final roadmapSvc = ref.read(roadmapServiceProvider);
    final roadmaps = roadmapSvc.filter(category: category);
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final topPadding = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Column(
        children: [
            // Header
            Padding(
              padding: EdgeInsets.fromLTRB(16, topPadding + 8, 16, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppTheme.overlay.withValues(alpha: 0.08),
                        shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.borderLight),
                      ),
                      child: Icon(
                        CupertinoIcons.back,
                        color: AppTheme.textPrimary,
                        size: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      sn.t('category_${category.toLowerCase().replaceAll(' ', '_')}'),
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Roadmap list
            Expanded(
              child: ListView.builder(
                padding:
                    EdgeInsets.fromLTRB(16, 0, 16, bottomPadding + 100),
                itemCount: roadmaps.length,
                itemBuilder: (context, index) {
                  final roadmap = roadmaps[index];
                  return Padding(
                    key: ValueKey(roadmap.id),
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SizedBox(
                      height: 120,
                      child: RoadmapCard(
                        roadmap: roadmap,
                        onTap: () async {
                          final full = await roadmapSvc
                              .loadRoadmap(roadmap.id);
                          if (full == null || !context.mounted) return;
                          context.push(AppRoutes.roadmap, extra: full);
                        },
                        t: sn.t,
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
