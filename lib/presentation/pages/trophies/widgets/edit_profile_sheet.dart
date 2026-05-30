import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/app_theme.dart';
import '../../../../core/providers/bridge_providers.dart';
import '../../../../core/services/config/profile_service.dart';
import '../../../../core/services/platform/logger_service.dart';
import '../../../../core/services/progress/xp_service.dart';
import '../../../widgets/shared/app_bottom_sheet.dart';
import '../../../widgets/shared/avatar_picker_sheet.dart';
import '../../../widgets/shared/avatar_widget.dart';

/// Edit profile bottom sheet
class EditProfileSheet extends ConsumerStatefulWidget {
  final String Function(String) t;
  final VoidCallback onSaved;

  const EditProfileSheet({
    super.key,
    required this.t,
    required this.onSaved,
  });

  static Future<void> show(
      BuildContext context, String Function(String) t, VoidCallback onSaved) {
    return showAppBottomSheet(
      context: context,
      builder: (context) => EditProfileSheet(t: t, onSaved: onSaved),
    );
  }

  @override
  ConsumerState<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends ConsumerState<EditProfileSheet> {
  late TextEditingController _nameController;
  late TextEditingController _lastNameController;
  String? _selectedAvatarId;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(profileServiceProvider).profile;
    _nameController = TextEditingController(text: profile.name ?? '');
    _lastNameController = TextEditingController(text: profile.lastName ?? '');
    _selectedAvatarId = profile.avatarId;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _lastNameController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    ref.read(hapticServiceProvider).buttonTap();
    final result = await AvatarPickerSheet.show(
      context,
      currentAvatarId: _selectedAvatarId,
    );
    if (result != null) {
      setState(() => _selectedAvatarId = result);
    }
  }

  Future<void> _save() async {
    ref.read(hapticServiceProvider).buttonTap();
    setState(() => _isSaving = true);
    final navigator = Navigator.of(context);

    try {
      final profileService = ref.read(profileServiceProvider);
      final name = _nameController.text.trim();
      if (name.isNotEmpty) {
        await profileService.setName(name);
      }

      final lastName = _lastNameController.text.trim();
      await profileService.setLastName(lastName);

      if (_selectedAvatarId != null) {
        await profileService.setAvatar(_selectedAvatarId!);
      } else {
        await profileService.clearAvatar();
      }

      if (!mounted) return;
      navigator.pop();
      widget.onSaved();
    } catch (e) {
      logger.warning('Failed to save profile', tag: 'EditProfileSheet', error: e);
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.t('auth_error_generic'))),
        );
      }
    }
  }

  String _translateLevelTitle(IXPService xpService) {
    final raw = widget.t(xpService.currentLevelTitle);
    if (xpService.currentLevel > XPService.levelTitles.length) {
      final n = xpService.currentLevel - XPService.levelTitles.length + 1;
      return raw.replaceAll('{n}', '$n');
    }
    return raw;
  }

  Widget _buildLevelSection() {
    final xpService = ref.read(xpServiceProvider);
    final progress = xpService.progressToNextLevel;

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppTheme.xpPrimary, AppTheme.xpSecondary],
            ),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            '${xpService.currentLevel}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _translateLevelTitle(xpService),
                style: TextStyle(
                  color: AppTheme.textPrimary.withValues(alpha: 0.8),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  minHeight: 4,
                  backgroundColor: AppTheme.overlay.withValues(alpha: 0.08),
                  valueColor:
                      const AlwaysStoppedAnimation(AppTheme.xpSecondary),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Text(
          '${xpService.totalXP} XP',
          style: TextStyle(
            color: AppTheme.textPrimary.withValues(alpha: 0.4),
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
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
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.overlay.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),

            // Avatar section
            GestureDetector(
              onTap: _pickAvatar,
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: AvatarWidget(
                      avatarId: _selectedAvatarId,
                      size: 88,
                      borderRadius: 24,
                      fallbackName: _nameController.text,
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: AppTheme.textTertiary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        CupertinoIcons.pencil,
                        size: 16,
                        color: AppTheme.background,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Level section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _buildLevelSection(),
            ),
            const SizedBox(height: 10),

            const SizedBox(height: 20),

            // Name inputs
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  TextField(
                    controller: _nameController,
                    style: TextStyle(color: AppTheme.textPrimary, fontSize: 16),
                    maxLength: ProfileService.maxNameLength,
                    textCapitalization: TextCapitalization.words,
                    textAlign: TextAlign.center,
                    decoration: InputDecoration(
                      hintText: widget.t('hint_first_name'),
                      hintStyle:
                          TextStyle(color: AppTheme.textPrimary.withValues(alpha: 0.3)),
                      filled: true,
                      fillColor: AppTheme.overlay.withValues(alpha: 0.04),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 14),
                      border: const OutlineInputBorder(
                        borderRadius: AppTheme.borderRadiusMedium,
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: AppTheme.borderRadiusMedium,
                        borderSide: BorderSide(
                            color: AppTheme.overlay.withValues(alpha: 0.06)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: AppTheme.borderRadiusMedium,
                        borderSide: BorderSide(
                            color: AppTheme.overlay.withValues(alpha: 0.15)),
                      ),
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _lastNameController,
                    style: TextStyle(color: AppTheme.textPrimary, fontSize: 16),
                    maxLength: ProfileService.maxNameLength,
                    textCapitalization: TextCapitalization.words,
                    textAlign: TextAlign.center,
                    decoration: InputDecoration(
                      hintText: widget.t('hint_last_name'),
                      hintStyle:
                          TextStyle(color: AppTheme.textPrimary.withValues(alpha: 0.3)),
                      filled: true,
                      fillColor: AppTheme.overlay.withValues(alpha: 0.04),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 14),
                      border: const OutlineInputBorder(
                        borderRadius: AppTheme.borderRadiusMedium,
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: AppTheme.borderRadiusMedium,
                        borderSide: BorderSide(
                            color: AppTheme.overlay.withValues(alpha: 0.06)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: AppTheme.borderRadiusMedium,
                        borderSide: BorderSide(
                            color: AppTheme.overlay.withValues(alpha: 0.15)),
                      ),
                      counterText: '',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Action buttons
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        ref.read(hapticServiceProvider).toggle();
                        Navigator.of(context).pop();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: AppTheme.overlay.withValues(alpha: 0.04),
                          borderRadius: AppTheme.borderRadiusMedium,
                          border: Border.all(
                              color: AppTheme.overlay.withValues(alpha: 0.08)),
                        ),
                        child: Text(
                          widget.t('cancel'),
                          style: TextStyle(
                            color: AppTheme.textPrimary.withValues(alpha: 0.6),
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: _isSaving ? null : _save,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: AppTheme.textPrimary,
                          borderRadius: AppTheme.borderRadiusMedium,
                        ),
                        child: _isSaving
                            ? SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor:
                                      AlwaysStoppedAnimation(AppTheme.background),
                                ),
                              )
                            : Text(
                                widget.t('save'),
                                style: TextStyle(
                                  color: AppTheme.background,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                                textAlign: TextAlign.center,
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
