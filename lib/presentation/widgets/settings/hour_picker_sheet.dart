import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_theme.dart';
import '../../../core/providers/bridge_providers.dart';

/// Bottom sheet hour picker matching the app's dark glassmorphism style.
class HourPickerSheet extends ConsumerStatefulWidget {
  final int currentHour;
  final String Function(int) formatHour;
  final String Function(String) t;

  const HourPickerSheet({
    super.key,
    required this.currentHour,
    required this.formatHour,
    required this.t,
  });

  @override
  ConsumerState<HourPickerSheet> createState() => _HourPickerSheetState();
}

class _HourPickerSheetState extends ConsumerState<HourPickerSheet> {
  late int _selected;
  late FixedExtentScrollController _scrollController;
  static const double _itemExtent = 48.0;
  static const double _wheelHeight = 200.0;
  static Color get _bg => AppTheme.sheetBackground;

  @override
  void initState() {
    super.initState();
    _selected = widget.currentHour;
    _scrollController = FixedExtentScrollController(
      initialItem: widget.currentHour,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.of(context).viewPadding.bottom;
    return Container(
      margin: EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: bottomPad + 16,
      ),
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.overlay.withValues(alpha: 0.08),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.overlay.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              widget.t('notification_time'),
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            // Scroll wheel
            SizedBox(
              height: _wheelHeight,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Selection band
                  Container(
                    height: _itemExtent,
                    margin: const EdgeInsets.symmetric(horizontal: 32),
                    decoration: BoxDecoration(
                      color: AppTheme.withOpacity(AppTheme.primaryCyan, 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppTheme.withOpacity(
                            AppTheme.primaryCyan, 0.2),
                      ),
                    ),
                  ),
                  // Wheel
                  ListWheelScrollView.useDelegate(
                    controller: _scrollController,
                    itemExtent: _itemExtent,
                    diameterRatio: 1.2,
                    perspective: 0.003,
                    physics: const FixedExtentScrollPhysics(),
                    onSelectedItemChanged: (index) {
                      _selected = index;
                    },
                    childDelegate: ListWheelChildBuilderDelegate(
                      childCount: 24,
                      builder: (context, index) {
                        return Center(
                          child: Text(
                            widget.formatHour(index),
                            style: TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 20,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  // Fade top
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: _itemExtent,
                    child: IgnorePointer(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [_bg, Colors.transparent],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Fade bottom
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    height: _itemExtent,
                    child: IgnorePointer(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [_bg, Colors.transparent],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Confirm button
            GestureDetector(
              onTap: () {
                ref.read(hapticServiceProvider).buttonTap();
                Navigator.of(context).pop(_selected);
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: AppTheme.withOpacity(AppTheme.primaryCyan, 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.withOpacity(AppTheme.primaryCyan, 0.25),
                  ),
                ),
                child: Center(
                  child: Text(
                    widget.t('save'),
                    style: TextStyle(
                      color: AppTheme.primaryCyan,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
