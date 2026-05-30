import 'package:flutter/cupertino.dart';

import '../../../core/app_theme.dart';
import '../../../core/utils/date_formatter.dart';

/// Minimalistic date picker bottom sheet with built-in calendar grid.
class ExamFormDatePickerSheet extends StatefulWidget {
  final DateTime selectedDate;
  final String Function(String) t;

  const ExamFormDatePickerSheet({
    super.key,
    required this.selectedDate,
    required this.t,
  });

  @override
  State<ExamFormDatePickerSheet> createState() =>
      _ExamFormDatePickerSheetState();
}

class _ExamFormDatePickerSheetState extends State<ExamFormDatePickerSheet> {
  late DateTime _picked;
  late DateTime _displayedMonth;

  static const _weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  late final DateTime _minMonth;
  late final DateTime _maxMonth;

  @override
  void initState() {
    super.initState();
    _picked = widget.selectedDate;
    _displayedMonth = DateTime(_picked.year, _picked.month);

    final now = DateTime.now();
    _minMonth = DateTime(now.year, now.month);
    final maxDate = now.add(const Duration(days: 365));
    _maxMonth = DateTime(maxDate.year, maxDate.month);
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _isToday(DateTime d) => _isSameDay(d, DateTime.now());

  bool get _canGoPrev =>
      _displayedMonth.year > _minMonth.year ||
      _displayedMonth.month > _minMonth.month;

  bool get _canGoNext =>
      _displayedMonth.year < _maxMonth.year ||
      _displayedMonth.month < _maxMonth.month;

  void _previousMonth() {
    if (!_canGoPrev) return;
    setState(() => _displayedMonth =
        DateTime(_displayedMonth.year, _displayedMonth.month - 1));
  }

  void _nextMonth() {
    if (!_canGoNext) return;
    setState(() => _displayedMonth =
        DateTime(_displayedMonth.year, _displayedMonth.month + 1));
  }

  bool _isDisabled(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (date.isBefore(today)) return true;
    final max = today.add(const Duration(days: 365));
    if (date.isAfter(max)) return true;
    return false;
  }

  void _selectDate(DateTime date) {
    setState(() => _picked = date);
    // Auto-close after a brief visual feedback
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) Navigator.of(context).pop(_picked);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.sheetBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 10, bottom: 16),
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.textPrimary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              // Month navigation
              _buildMonthNav(),
              const SizedBox(height: 16),
              // Weekday header
              _buildWeekdayRow(),
              const SizedBox(height: 8),
              // Date grid
              _buildGrid(),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMonthNav() {
    final monthName = DateFormatter.monthFull(_displayedMonth.month);
    final year = _displayedMonth.year;
    final canPrev = _canGoPrev;
    final canNext = _canGoNext;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: canPrev ? _previousMonth : null,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Icon(
                CupertinoIcons.chevron_left,
                size: 16,
                color: AppTheme.textPrimary
                    .withValues(alpha: canPrev ? 0.6 : 0.12),
              ),
            ),
          ),
          Text(
            '$monthName $year',
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.2,
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: canNext ? _nextMonth : null,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Icon(
                CupertinoIcons.chevron_right,
                size: 16,
                color: AppTheme.textPrimary
                    .withValues(alpha: canNext ? 0.6 : 0.12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeekdayRow() {
    return Row(
      children: _weekdays
          .map((d) => Expanded(
                child: Center(
                  child: Text(
                    d,
                    style: TextStyle(
                      color: AppTheme.textPrimary.withValues(alpha: 0.30),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ))
          .toList(),
    );
  }

  Widget _buildGrid() {
    final first =
        DateTime(_displayedMonth.year, _displayedMonth.month, 1);
    final startWeekday = (first.weekday - 1) % 7;
    final daysInMonth =
        DateTime(_displayedMonth.year, _displayedMonth.month + 1, 0).day;
    final totalCells = startWeekday + daysInMonth;
    final rows = (totalCells / 7).ceil();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(rows, (row) {
        return Row(
          children: List.generate(7, (col) {
            final index = row * 7 + col;
            if (index < startWeekday ||
                index >= startWeekday + daysInMonth) {
              return const Expanded(child: SizedBox(height: 42));
            }

            final day = index - startWeekday + 1;
            final date = DateTime(
                _displayedMonth.year, _displayedMonth.month, day);
            final isSelected = _isSameDay(date, _picked);
            final isToday = _isToday(date);
            final disabled = _isDisabled(date);

            return Expanded(
              child: GestureDetector(
                onTap: disabled
                    ? null
                    : () => _selectDate(date),
                child: Container(
                  height: 42,
                  margin: const EdgeInsets.all(1),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.primaryCyan.withValues(alpha: 0.15)
                        : null,
                    shape: BoxShape.circle,
                    border: isSelected
                        ? Border.all(
                            color: AppTheme.primaryCyan.withValues(alpha: 0.6),
                            width: 1.5,
                          )
                        : (!isSelected && isToday)
                            ? Border.all(
                                color: AppTheme.textPrimary
                                    .withValues(alpha: 0.12),
                                width: 1,
                              )
                            : null,
                  ),
                  child: Center(
                    child: Text(
                      '$day',
                      style: TextStyle(
                        color: isSelected
                            ? AppTheme.primaryCyan
                            : disabled
                                ? AppTheme.textPrimary
                                    .withValues(alpha: 0.15)
                                : AppTheme.textPrimary
                                    .withValues(alpha: 0.75),
                        fontSize: 14,
                        fontWeight: isSelected || isToday
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      }),
    );
  }
}

/// An icon that pulses between 40% and 100% opacity.
class PulsingIcon extends StatefulWidget {
  final IconData icon;
  final Color color;

  const PulsingIcon({
    super.key,
    required this.icon,
    required this.color,
  });

  @override
  State<PulsingIcon> createState() => _PulsingIconState();
}

class _PulsingIconState extends State<PulsingIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.4, end: 1.0).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
      ),
      child: Icon(widget.icon, color: widget.color, size: 20),
    );
  }
}
