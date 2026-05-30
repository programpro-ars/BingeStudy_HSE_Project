import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_theme.dart';
import '../../../core/avatar_data.dart';
import '../../../core/localization/translations.dart';
import '../../../core/providers/bridge_providers.dart';
import '../../../core/services/platform/haptic_service.dart';
import 'app_bottom_sheet.dart';
import 'avatar_widget.dart';

/// Premium bottom sheet for selecting a pre-generated avatar from a 3x3 grid.
/// Features staggered entrance animations, selection preview with glow ring,
/// and polished grid item interactions.
class AvatarPickerSheet extends ConsumerStatefulWidget {
  final String? currentAvatarId;

  const AvatarPickerSheet({super.key, this.currentAvatarId});

  /// Shows the picker and returns the selected avatar ID, or null if cancelled.
  static Future<String?> show(BuildContext context, {String? currentAvatarId}) {
    return showAppBottomSheet<String>(
      context: context,
      builder: (_) => AvatarPickerSheet(currentAvatarId: currentAvatarId),
    );
  }

  @override
  ConsumerState<AvatarPickerSheet> createState() => _AvatarPickerSheetState();
}

class _AvatarPickerSheetState extends ConsumerState<AvatarPickerSheet>
    with TickerProviderStateMixin {
  late String? _selectedId;

  // Animation controllers
  late AnimationController _entryController;
  late AnimationController _glowController;

  // Staggered entry animations
  late Animation<double> _titleEntry;
  late Animation<double> _previewEntry;
  late List<Animation<double>> _gridEntries;
  late Animation<double> _buttonEntry;

  static const _accentColor = Color(0xFF4FC3F7);

  IHapticService get _haptics => ref.read(hapticServiceProvider);
  String _t(String key) => Translations.get(key, ref.read(settingsServiceProvider).language);

  @override
  void initState() {
    super.initState();
    _selectedId = widget.currentAvatarId;

    _setupAnimations();
    _startAnimations();
  }

  void _setupAnimations() {
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    // Title (0-30%)
    _titleEntry = CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0, 0.3, curve: Curves.easeOut),
    );

    // Preview (10-45%)
    _previewEntry = CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.1, 0.45, curve: Curves.easeOutBack),
    );

    // Grid items (25-80%, staggered by index * 0.05)
    _gridEntries = List.generate(9, (index) {
      final start = 0.25 + index * 0.05;
      final end = (start + 0.2).clamp(0.0, 1.0);
      return CurvedAnimation(
        parent: _entryController,
        curve: Interval(start, end, curve: Curves.easeOutBack),
      );
    });

    // Button (70-100%)
    _buttonEntry = CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.7, 1.0, curve: Curves.easeOutCubic),
    );
  }

  void _startAnimations() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _entryController.forward();
        _glowController.repeat(reverse: true);
      }
    });
  }

  @override
  void dispose() {
    _entryController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  void _onSelect(String id) {
    if (id == _selectedId) return;
    _haptics.buttonTap();
    setState(() => _selectedId = id);
  }

  void _onSave() {
    _haptics.buttonTap();
    Navigator.of(context).pop(_selectedId);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_entryController, _glowController]),
      builder: (context, _) => _buildSheet(),
    );
  }

  Widget _buildSheet() {
    return Container(
      margin: EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: MediaQuery.of(context).viewPadding.bottom + 16,
      ),
      decoration: BoxDecoration(
        color: AppTheme.sheetBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.overlay.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: AppTheme.overlay.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),

          // Title
          _buildTitle(),
          const SizedBox(height: 16),

          // Preview
          _buildPreview(),
          const SizedBox(height: 16),

          // Grid
          _buildGrid(),
          const SizedBox(height: 20),

          // Save button
          _buildSaveButton(),
        ],
      ),
    );
  }

  Widget _buildTitle() {
    return Transform.translate(
      offset: Offset(0, 12 * (1 - _titleEntry.value)),
      child: Opacity(
        opacity: _titleEntry.value.clamp(0.0, 1.0),
        child: Text(
          _t('choose_avatar'),
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildPreview() {
    final glowValue = math.sin(_glowController.value * math.pi);
    final floatOffset = glowValue * 3;
    final hasSelection = _selectedId != null;

    return Transform.translate(
      offset: Offset(0, hasSelection ? -floatOffset : 0),
      child: Transform.scale(
        scale: _previewEntry.value,
        child: Opacity(
          opacity: _previewEntry.value.clamp(0.0, 1.0),
          child: SizedBox(
            height: 80,
            child: AnimatedSwitcher(
              duration: AppTheme.animationNormal,
              switchInCurve: Curves.easeOutBack,
              switchOutCurve: Curves.easeIn,
              transitionBuilder: (child, animation) {
                return ScaleTransition(
                  scale: animation,
                  child: FadeTransition(opacity: animation, child: child),
                );
              },
              child: hasSelection
                  ? _buildSelectedPreview(glowValue)
                  : _buildEmptyPreview(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSelectedPreview(double glowValue) {
    final glowRadius = 16.0 + glowValue * 8;
    final glowOpacity = 0.15 + glowValue * 0.1;

    return Container(
      key: ValueKey('preview_$_selectedId'),
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: _accentColor.withValues(alpha: glowOpacity),
            blurRadius: glowRadius,
            spreadRadius: 2,
          ),
          BoxShadow(
            color: _accentColor.withValues(alpha: glowOpacity * 0.5),
            blurRadius: glowRadius * 2,
          ),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: _accentColor.withValues(alpha: 0.5 + glowValue * 0.3),
            width: 2,
          ),
        ),
        padding: const EdgeInsets.all(2),
        child: ClipOval(
          child: AvatarWidget(
            avatarId: _selectedId!,
            size: 72,
            borderRadius: 36,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyPreview() {
    return Container(
      key: const ValueKey('preview_empty'),
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppTheme.overlay.withValues(alpha: 0.04),
        border: Border.all(
          color: AppTheme.overlay.withValues(alpha: 0.08),
          width: 1.5,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            CupertinoIcons.person_fill,
            color: AppTheme.textPrimary.withValues(alpha: 0.2),
            size: 28,
          ),
          const SizedBox(height: 2),
          Text(
            _t('tap_below'),
            style: TextStyle(
              color: AppTheme.textPrimary.withValues(alpha: 0.2),
              fontSize: 9,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGrid() {
    const ids = AvatarData.avatarIds;
    final hasSelection = _selectedId != null;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
        ),
        itemCount: ids.length,
        itemBuilder: (context, index) {
          final id = ids[index];
          final isSelected = id == _selectedId;
          final entryValue = index < _gridEntries.length
              ? _gridEntries[index].value
              : 1.0;

          return Transform.scale(
            scale: entryValue,
            child: Opacity(
              opacity: entryValue.clamp(0.0, 1.0),
              child: _AvatarGridItem(
                id: id,
                isSelected: isSelected,
                isDimmed: hasSelection && !isSelected,
                onTap: () => _onSelect(id),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSaveButton() {
    final hasSelection = _selectedId != null;

    return Transform.translate(
      offset: Offset(0, 20 * (1 - _buttonEntry.value)),
      child: Opacity(
        opacity: _buttonEntry.value.clamp(0.0, 1.0),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: GestureDetector(
            onTap: hasSelection ? _onSave : null,
            child: AnimatedContainer(
              duration: AppTheme.animationNormal,
              curve: Curves.easeOutCubic,
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                gradient: hasSelection
                    ? LinearGradient(
                        colors: [
                          _accentColor.withValues(alpha: 0.15),
                          _accentColor.withValues(alpha: 0.08),
                        ],
                      )
                    : null,
                color: hasSelection
                    ? null
                    : AppTheme.overlay.withValues(alpha: 0.04),
                borderRadius: AppTheme.borderRadiusMedium,
                border: Border.all(
                  color: hasSelection
                      ? _accentColor.withValues(alpha: 0.3)
                      : AppTheme.overlay.withValues(alpha: 0.06),
                ),
                boxShadow: hasSelection
                    ? [
                        BoxShadow(
                          color: _accentColor.withValues(alpha: 0.1),
                          blurRadius: 12,
                        ),
                      ]
                    : null,
              ),
              child: AnimatedDefaultTextStyle(
                duration: AppTheme.animationNormal,
                style: TextStyle(
                  color: hasSelection
                      ? _accentColor
                      : AppTheme.textPrimary.withValues(alpha: 0.2),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
                child: Text(
                  _t('save'),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AvatarGridItem extends StatelessWidget {
  final String id;
  final bool isSelected;
  final bool isDimmed;
  final VoidCallback onTap;

  static const _accentColor = Color(0xFF4FC3F7);

  const _AvatarGridItem({
    required this.id,
    required this.isSelected,
    required this.isDimmed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: isSelected ? 1.08 : 0.95, end: 1.0),
        duration: const Duration(milliseconds: 400),
        curve: Curves.elasticOut,
        key: ValueKey('${id}_$isSelected'),
        builder: (context, scale, child) {
          return Transform.scale(
            scale: scale,
            child: child,
          );
        },
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: isDimmed ? 0.5 : 1.0,
          child: AnimatedContainer(
            duration: AppTheme.animationNormal,
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected
                    ? _accentColor
                    : AppTheme.overlay.withValues(alpha: 0.06),
                width: isSelected ? 2.5 : 1.5,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: _accentColor.withValues(alpha: 0.25),
                        blurRadius: 16,
                        spreadRadius: 1,
                      ),
                      BoxShadow(
                        color: _accentColor.withValues(alpha: 0.1),
                        blurRadius: 30,
                      ),
                    ]
                  : null,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: AvatarWidget(
                avatarId: id,
                size: double.infinity,
                borderRadius: 18,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
