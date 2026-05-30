import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_router.dart';
import '../../core/app_theme.dart';
import '../../core/constants/constants.dart';
import '../../core/providers/bridge_providers.dart';
import '../../core/providers/settings_provider.dart';
import '../../domain/entities/roadmap.dart';
import '../utils/safe_state_mixin.dart';
import '../widgets/cards/roadmap_card.dart';
import '../widgets/glass_container_widget.dart';


/// Main page for browsing and selecting roadmaps.
/// Tab-badge layout with "Started", "Explore", and category filters.
class MapsPage extends ConsumerStatefulWidget {
  const MapsPage({super.key});

  @override
  ConsumerState<MapsPage> createState() => _MapsPageState();
}

class _MapsPageState extends ConsumerState<MapsPage> with SafeStateMixin {
  SettingsStateNotifier get _sn => ref.read(settingsProvider.notifier);
  late StreamSubscription<String> _progressSub;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  List<Roadmap> _searchResults = [];
  Timer? _debounceTimer;
  bool _loadingRoadmap = false;
  bool _isLoadingRoadmaps = true;

  /// null = "Explore" (default), 'started' = Started tab, otherwise a category name
  String? _activeTab;

  /// Cached category roadmap lists — rebuilt only when data changes.
  final Map<String, List<Roadmap>> _categoryCache = {};
  List<Roadmap>? _startedCache;
  bool _imagesPrecached = false;

  static const _categoryOrder = AppConstants.categoryOrder;
  static const _popularityOrder = AppConstants.roadmapPopularityOrder;

  bool get _hasStartedRoadmaps =>
      ref.read(roadmapProgressServiceProvider).getStartedRoadmapIds().isNotEmpty;

  bool get _isSearching => _searchQuery.isNotEmpty;

  @override
  void initState() {
    super.initState();
    // Invalidate started cache when any progress is recorded.
    _progressSub = ref.read(roadmapProgressServiceProvider).progressUpdatedStream
        .listen((_) {
      if (!mounted) return;
      _startedCache = null;
      if (_activeTab == 'started') safeSetState();
    });
    // Wait for RoadmapService readiness if not yet initialized.
    _awaitRoadmapsReady();
  }

  Future<void> _awaitRoadmapsReady() async {
    final roadmapSvc = ref.read(roadmapServiceProvider);
    if (roadmapSvc.isInitialized) {
      _isLoadingRoadmaps = false;
      return;
    }

    await roadmapSvc.ready;
    if (!mounted) return;
    _isLoadingRoadmaps = false;
    _invalidateCaches();
    _precacheImages();
    safeSetState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _precacheImages();
  }

  @override
  void dispose() {
    _progressSub.cancel();
    _debounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _invalidateCaches() {
    _categoryCache.clear();
    _startedCache = null;
  }

  List<Roadmap> _buildCategoryList(String category) {
    try {
      final roadmaps =
          List<Roadmap>.of(ref.read(roadmapServiceProvider).filter(category: category));
      roadmaps.sort((a, b) {
        final pa = _popularityOrder[a.id] ?? 99;
        final pb = _popularityOrder[b.id] ?? 99;
        return pa.compareTo(pb);
      });
      return roadmaps;
    } catch (e) {
      return [];
    }
  }

  void _precacheImages() {
    if (_imagesPrecached) return;
    final roadmapSvc = ref.read(roadmapServiceProvider);
    if (!roadmapSvc.isInitialized) return;
    _imagesPrecached = true;
    try {
      final allRoadmaps = roadmapSvc.filter();
      for (final roadmap in allRoadmaps) {
        final path = roadmap.iconImage ?? 'assets/roadmaps/icons/${roadmap.id}.png';
        precacheImage(AssetImage(path), context).catchError((_) {
          // Asset missing or decode failure — ignore, errorBuilder handles it
        });
      }
    } catch (_) {
      // filter() may fail if manifest is corrupted
    }
  }

  void _onSearchChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(AppTheme.animationNormal, () {
      if (mounted) {
        setState(() {
          _searchQuery = query;
          if (query.isNotEmpty) {
            try {
              _searchResults = ref.read(roadmapServiceProvider).filter(query: query);
            } catch (_) {
              _searchResults = [];
            }
          } else {
            _searchResults = [];
          }
        });
      }
    });
  }

  Future<void> _onRoadmapTap(Roadmap roadmap) async {
    // Guard against double-taps spawning multiple isolates
    if (_loadingRoadmap) return;
    _loadingRoadmap = true;

    try {
      // Load full roadmap data (sections/subtopics) lazily before navigating
      final fullRoadmap =
          await ref.read(roadmapServiceProvider).loadRoadmap(roadmap.id);
      if (!mounted || fullRoadmap == null) return;

      await context.push(AppRoutes.roadmap, extra: fullRoadmap);
      if (mounted) safeSetState();
    } finally {
      _loadingRoadmap = false;
    }
  }

  void _onCategoryTap(String category) {
    context.push(AppRoutes.categoryPath(category)).then((_) {
      if (mounted) safeSetState();
    });
  }

  List<Roadmap> _getStartedRoadmaps() {
    if (_startedCache != null) return _startedCache!;
    final progressSvc = ref.read(roadmapProgressServiceProvider);
    final roadmapSvc = ref.read(roadmapServiceProvider);
    final startedIds = progressSvc.getStartedRoadmapIds();
    final roadmaps = startedIds
        .map(roadmapSvc.getRoadmapById)
        .whereType<Roadmap>()
        .toList();
    roadmaps.sort((a, b) {
      final pa = progressSvc.getProgress(a.id);
      final pb = progressSvc.getProgress(b.id);
      final ta = pa?.lastStudiedAt ?? DateTime(2000);
      final tb = pb?.lastStudiedAt ?? DateTime(2000);
      return tb.compareTo(ta);
    });
    _startedCache = roadmaps;
    return roadmaps;
  }

  List<Roadmap> _getRoadmapsForCategory(String category) {
    if (!ref.read(roadmapServiceProvider).isInitialized) {
      return _buildCategoryList(category);
    }
    return _categoryCache[category] ??= _buildCategoryList(category);
  }

  // -- Tab badge row --

  Widget _buildTabBadges() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          // "Started" badge (only if user has started roadmaps)
          if (_hasStartedRoadmaps) ...[
            _TabBadge(
              label: _sn.t('started'),
              isSelected: _activeTab == 'started',
              onTap: () => setState(
                  () => _activeTab = _activeTab == 'started' ? null : 'started'),
            ),
            const SizedBox(width: 20),
          ],

          // "Explore" badge
          _TabBadge(
            label: _sn.t('explore'),
            isSelected: _activeTab == null,
            onTap: () => setState(() => _activeTab = null),
          ),
        ],
      ),
    );
  }

  // -- Body content based on active tab --

  Widget _buildBody(double bottomPadding) {
    if (_isLoadingRoadmaps) {
      return const Center(child: CircularProgressIndicator.adaptive());
    }
    if (_isSearching) return _buildSearchResults(bottomPadding);
    if (_activeTab == 'started') return _buildStartedView(bottomPadding);
    return _buildExploreView(bottomPadding);
  }

  Widget _buildSearchResults(double bottomPadding) {
    if (_searchResults.isEmpty) {
      return _EmptyState(
        t: _sn.t,
        onClearSearch: () {
          setState(() {
            _searchController.clear();
            _searchQuery = '';
            _searchResults = [];
          });
        },
      );
    }
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottomPadding + 100),
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        final roadmap = _searchResults[index];
        return Padding(
          key: ValueKey(roadmap.id),
          padding: const EdgeInsets.only(bottom: 12),
          child: SizedBox(
            height: 120,
            child: RoadmapCard(
              roadmap: roadmap,
              onTap: () => _onRoadmapTap(roadmap),
              t: _sn.t,
            ),
          ),
        );
      },
    );
  }

  Widget _buildStartedView(double bottomPadding) {
    final started = _getStartedRoadmaps();
    if (started.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            _sn.t('no_started_roadmaps'),
            style: TextStyle(
              color: AppTheme.textDisabled,
              fontSize: 15,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottomPadding + 100),
      itemCount: started.length,
      itemBuilder: (context, index) {
        final roadmap = started[index];
        return Padding(
          key: ValueKey(roadmap.id),
          padding: const EdgeInsets.only(bottom: 12),
          child: SizedBox(
            height: 120,
            child: RoadmapCard(
              roadmap: roadmap,
              onTap: () => _onRoadmapTap(roadmap),
              t: _sn.t,
            ),
          ),
        );
      },
    );
  }

  Widget _buildExploreView(double bottomPadding) {
    return SingleChildScrollView(
      padding: EdgeInsets.only(bottom: bottomPadding + 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category rows
          for (final category in _categoryOrder)
            _CategorySection(
              category: category,
              label: _sn.t(
                  'category_${category.toLowerCase().replaceAll(' ', '_')}'),
              roadmaps: _getRoadmapsForCategory(category),
              onTap: _onRoadmapTap,
              onCategoryTap: () => _onCategoryTap(category),
              t: _sn.t,
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Invalidate caches when language changes
    ref.listen(settingsProvider, (prev, next) {
      if (prev?.language != next.language) {
        _invalidateCaches();
      }
    });
    ref.watch(settingsProvider.select((s) => s.language));
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          // Header with search
          Padding(
            padding: EdgeInsets.fromLTRB(
                16, MediaQuery.of(context).padding.top + 12, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _sn.t('roadmaps'),
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                _SearchBar(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  hintText: _sn.t('search_roadmaps'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Tab badges
          _buildTabBadges(),

          const SizedBox(height: 12),

          // Body content
          Expanded(child: _buildBody(bottomPadding)),
        ],
      ),
    );
  }
}

// -- Tab badge (clickable pill) --

class _TabBadge extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabBadge({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? AppTheme.textPrimary
                    : AppTheme.textDisabled,
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            AnimatedContainer(
              duration: AppTheme.animationFast,
              height: 2,
              width: isSelected ? 20 : 0,
              decoration: BoxDecoration(
                color: AppTheme.textPrimary,
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ],
          ),
        ),
      ),
    );
  }
}

// -- Horizontal scrollable row of roadmap cards --

class _HorizontalCardRow extends StatelessWidget {
  final List<Roadmap> roadmaps;
  final void Function(Roadmap) onTap;
  final String Function(String) t;

  const _HorizontalCardRow({
    required this.roadmaps,
    required this.onTap,
    required this.t,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: roadmaps.length,
        itemBuilder: (context, index) {
          final roadmap = roadmaps[index];
          return Padding(
            padding:
                EdgeInsets.only(right: index < roadmaps.length - 1 ? 12 : 0),
            child: SizedBox(
              width: 280,
              child: RoadmapCard(
                roadmap: roadmap,
                onTap: () => onTap(roadmap),
                t: t,
              ),
            ),
          );
        },
      ),
    );
  }
}

// -- Category section with header + horizontal card row --

class _CategorySection extends StatelessWidget {
  final String category;
  final String label;
  final List<Roadmap> roadmaps;
  final void Function(Roadmap) onTap;
  final VoidCallback onCategoryTap;
  final String Function(String) t;

  const _CategorySection({
    required this.category,
    required this.label,
    required this.roadmaps,
    required this.onTap,
    required this.onCategoryTap,
    required this.t,
  });

  @override
  Widget build(BuildContext context) {
    if (roadmaps.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: GestureDetector(
              onTap: onCategoryTap,
              child: Row(
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    CupertinoIcons.chevron_right,
                    color: AppTheme.textDisabled,
                    size: 14,
                  ),
                ],
              ),
            ),
          ),
          _HorizontalCardRow(
            roadmaps: roadmaps,
            onTap: onTap,
            t: t,
          ),
        ],
      ),
    );
  }
}

// -- Search bar --

class _SearchBar extends StatefulWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String hintText;

  const _SearchBar({
    required this.controller,
    required this.onChanged,
    required this.hintText,
  });

  @override
  State<_SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<_SearchBar> {
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _hasText = widget.controller.text.isNotEmpty;
    widget.controller.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    final hasText = widget.controller.text.isNotEmpty;
    if (hasText != _hasText) {
      setState(() => _hasText = hasText);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      borderRadius: AppTheme.borderRadiusMedium,
      sigma: 8,
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: AppTheme.overlay.withValues(alpha: 0.08),
          borderRadius: AppTheme.borderRadiusMedium,
          border: Border.all(color: AppTheme.borderLight),
        ),
        child: Row(
          children: [
            const SizedBox(width: 12),
            Icon(
              CupertinoIcons.search,
              color: AppTheme.textDisabled,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: widget.controller,
                onChanged: widget.onChanged,
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 15,
                  height: 1.0,
                ),
                textAlignVertical: TextAlignVertical.center,
                decoration: InputDecoration(
                  hintText: widget.hintText,
                  hintStyle: TextStyle(
                    color: AppTheme.textDisabled,
                    fontSize: 15,
                    height: 1.0,
                  ),
                  border: InputBorder.none,
                  isDense: false,
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            if (_hasText)
              GestureDetector(
                onTap: () {
                  widget.controller.clear();
                  widget.onChanged('');
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Icon(
                    CupertinoIcons.xmark,
                    color: AppTheme.textPrimary.withValues(alpha: 0.3),
                    size: 16,
                  ),
                ),
              )
            else
              const SizedBox(width: 12),
          ],
        ),
      ),
    );
  }
}

// -- Empty search results --

class _EmptyState extends StatelessWidget {
  final String Function(String) t;
  final VoidCallback onClearSearch;

  const _EmptyState({
    required this.t,
    required this.onClearSearch,
  });

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 60),
            child: Column(
              children: [
                Icon(
                  Icons.search_off_rounded,
                  color: AppTheme.textDisabled,
                  size: 36,
                ),
                const SizedBox(height: 16),
                Text(
                  t('no_results'),
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
