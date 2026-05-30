import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/app_theme.dart';

class StudySessionResultContent extends StatefulWidget {
  final int score;
  final int totalAnswered;
  final List<Map<String, dynamic>>? analysisResults;
  final bool isAnalyzing;
  final String scoreLabel;
  final String outstandingText;
  final String goodJobText;
  final String keepPracticingText;
  final String correctLabel;
  final String wrongLabel;
  final String totalLabel;
  final String analyzingLabel;

  const StudySessionResultContent({
    super.key,
    required this.score,
    required this.totalAnswered,
    this.analysisResults,
    this.isAnalyzing = false,
    required this.scoreLabel,
    required this.outstandingText,
    required this.goodJobText,
    required this.keepPracticingText,
    this.correctLabel = 'correct',
    this.wrongLabel = 'wrong',
    this.totalLabel = 'total',
    this.analyzingLabel = 'Analyzing...',
  });

  @override
  State<StudySessionResultContent> createState() =>
      _StudySessionResultContentState();
}

class _StudySessionResultContentState extends State<StudySessionResultContent>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _ringAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _statsAnimation;
  late Animation<double> _skillsAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _ringAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.5, curve: Curves.easeOutCubic),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.15, 0.4, curve: Curves.easeOut),
    );

    _statsAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.3, 0.6, curve: Curves.easeOutCubic),
    );

    _skillsAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.5, 0.9, curve: Curves.easeOut),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double percentage =
        widget.totalAnswered > 0 ? widget.score / widget.totalAnswered : 0.0;
    final accentColor = _getAccentColor(percentage);
    final message = _getPerformanceMessage(percentage);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated ring with score
            _buildScoreRing(percentage, accentColor),

            const SizedBox(height: 8),

            // Performance message
            FadeTransition(
              opacity: _fadeAnimation,
              child: Text(
                message,
                style: TextStyle(
                  color: AppTheme.textPrimary.withValues(alpha: 0.55),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Stats row
            SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.2),
                end: Offset.zero,
              ).animate(_statsAnimation),
              child: FadeTransition(
                opacity: _statsAnimation,
                child: _buildStatsRow(),
              ),
            ),

            // Skill breakdown
            if (widget.isAnalyzing ||
                (widget.analysisResults != null &&
                    widget.analysisResults!.isNotEmpty)) ...[
              const SizedBox(height: 16),
              FadeTransition(
                opacity: _skillsAnimation,
                child: widget.isAnalyzing
                    ? _buildLoadingState()
                    : _buildSkillBreakdown(widget.analysisResults!),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildScoreRing(double percentage, Color accentColor) {
    final targetPercent = (percentage * 100).round();
    final displayPercent = (_ringAnimation.value * targetPercent).round();

    const size = 120.0;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background ring
          CustomPaint(
            size: const Size(size, size),
            painter: _RingPainter(
              progress: 1.0,
              color: AppTheme.overlay.withValues(alpha: 0.06),
              strokeWidth: 6,
            ),
          ),
          // Progress ring
          CustomPaint(
            size: const Size(size, size),
            painter: _RingPainter(
              progress: _ringAnimation.value * percentage,
              color: accentColor,
              strokeWidth: 6,
            ),
          ),
          // Score text
          FadeTransition(
            opacity: _fadeAnimation,
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$displayPercent',
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 36,
                      fontWeight: FontWeight.w600,
                      height: 1,
                    ),
                  ),
                  TextSpan(
                    text: '%',
                    style: TextStyle(
                      color: AppTheme.textPrimary.withValues(alpha: 0.5),
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    final wrong = widget.totalAnswered - widget.score;

    return Row(
      children: [
        Expanded(
          child: _buildStatChip(
              widget.score.toString(), widget.correctLabel, AppTheme.primaryGreen),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatChip(wrong.toString(), widget.wrongLabel,
              wrong > 0 ? AppTheme.primaryRed : AppTheme.textDisabled),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatChip(
              widget.totalAnswered.toString(), widget.totalLabel, AppTheme.textSecondary),
        ),
      ],
    );
  }

  Widget _buildStatChip(String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.overlay.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppTheme.overlay.withValues(alpha: 0.06),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: AppTheme.textPrimary.withValues(alpha: 0.4),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 12,
          height: 12,
          child: CircularProgressIndicator(
            strokeWidth: 1.5,
            color: AppTheme.primaryCyan.withValues(alpha: 0.6),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            widget.analyzingLabel,
            style: TextStyle(
              color: AppTheme.textPrimary.withValues(alpha: 0.4),
              fontSize: 12,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildSkillBreakdown(List<Map<String, dynamic>> results) {
    final sortedResults = List<Map<String, dynamic>>.from(results)
      ..sort((a, b) => (b['score'] as int).compareTo(a['score'] as int));

    // Show max 4 skills to keep compact
    final displayResults = sortedResults.take(4).toList();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.overlay.withValues(alpha: 0.03),
        borderRadius: AppTheme.borderRadiusMedium,
        border: Border.all(
          color: AppTheme.overlay.withValues(alpha: 0.05),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...displayResults.asMap().entries.map((entry) {
            final isLast = entry.key == displayResults.length - 1;
            return TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: Duration(milliseconds: 300 + (entry.key * 80)),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: _buildSkillBar(entry.value, value, isLast: isLast),
                );
              },
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSkillBar(Map<String, dynamic> result, double animValue,
      {bool isLast = false}) {
    final subtopic = result['subtopic'] as String;
    final scorePercent = result['score'] as int;
    final progress = scorePercent / 100.0;
    final color = _getBarColor(progress);

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              subtopic,
              style: TextStyle(
                color: AppTheme.textPrimary.withValues(alpha: 0.65),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  children: [
                    Container(
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppTheme.overlay.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOutCubic,
                      height: 4,
                      width: constraints.maxWidth * progress * animValue,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 32,
            child: Text(
              '$scorePercent%',
              textAlign: TextAlign.end,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getBarColor(double progress) {
    if (progress >= 0.8) return AppTheme.primaryGreen;
    if (progress >= 0.6) return AppTheme.primaryYellow;
    if (progress >= 0.4) return AppTheme.primaryOrange;
    return AppTheme.primaryRed;
  }

  Color _getAccentColor(double percentage) {
    if (percentage >= 0.8) return AppTheme.primaryGreen;
    if (percentage >= 0.6) return AppTheme.primaryYellow;
    if (percentage >= 0.4) return AppTheme.primaryOrange;
    return AppTheme.primaryRed;
  }

  String _getPerformanceMessage(double percentage) {
    if (percentage >= 0.9) return widget.outstandingText;
    if (percentage >= 0.8) return widget.outstandingText;
    if (percentage >= 0.5) return widget.goodJobText;
    return widget.keepPracticingText;
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final double strokeWidth;

  _RingPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * math.pi * progress;
    const startAngle = -math.pi / 2;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
