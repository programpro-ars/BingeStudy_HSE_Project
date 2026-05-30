import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../core/app_theme.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/localization/translations.dart';

/// Student persona for the rotating avatar panel.
class _StudentPersona {
  final String assetPath;
  final String name;
  final String subject;

  const _StudentPersona({
    required this.assetPath,
    required this.name,
    required this.subject,
  });
}

/// Localized student names, gender-matched to the student images.
/// student-1,3,5,7,9 = female; student-2,4,6,8,10 = male.
const _studentNames = <String, List<String>>{
  'en': ['Emma', 'Daniel', 'Sophie', 'Max', 'Lily', 'James', 'Maria', 'Oliver', 'Anna', 'Robert'],
  'ru': ['Анна', 'Дмитрий', 'Софья', 'Максим', 'Лиля', 'Артём', 'Мария', 'Олег', 'Катя', 'Роман'],
  'zh': ['小美', '大伟', '小红', '小明', '小丽', '建华', '小芳', '志强', '小雪', '小龙'],
  'es': ['Lucía', 'Carlos', 'Sofía', 'Pablo', 'Valentina', 'Diego', 'Camila', 'Andrés', 'Isabel', 'Roberto'],
  'de': ['Emma', 'Felix', 'Sophie', 'Max', 'Lena', 'Jan', 'Maria', 'Tim', 'Anna', 'Robert'],
  'fr': ['Emma', 'Lucas', 'Sophie', 'Maxime', 'Léa', 'Jules', 'Maria', 'Hugo', 'Claire', 'Robert'],
  'ja': ['美咲', '大輝', '陽菜', '翔太', '花', '健太', '真理', '拓海', '彩', '翔'],
  'cs': ['Eliška', 'Daniel', 'Tereza', 'Marek', 'Adéla', 'Jakub', 'Marie', 'Tomáš', 'Anna', 'Robert'],
  'hi': ['प्रिया', 'आर्यन', 'अनन्या', 'विवान', 'निशा', 'अभय', 'मीरा', 'राहुल', 'काव्या', 'अर्जुन'],
  'ar': ['نور', 'أحمد', 'سارة', 'محمد', 'ليلى', 'يوسف', 'مريم', 'عمر', 'هند', 'خالد'],
};

/// Topic input screen for the hook mini app.
///
/// Shows a rotating avatar panel with student personas and a text field
/// with typewriter hint animation cycling through localized subjects.
class HookTopicInput extends StatefulWidget {
  final String Function(String) t;
  final String language;
  final ValueChanged<String> onSubmit;
  final VoidCallback? onSkip;
  final String? errorMessage;

  const HookTopicInput({
    super.key,
    required this.t,
    required this.language,
    required this.onSubmit,
    this.onSkip,
    this.errorMessage,
  });

  @override
  State<HookTopicInput> createState() => _HookTopicInputState();
}

class _HookTopicInputState extends State<HookTopicInput>
    with TickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  late final VoidCallback _controllerListener;

  // Typewriter animation
  String _hintText = '';
  Timer? _animationTimer;
  bool _isAnimating = false;
  int _cycleGeneration = 0;
  final Random _random = Random();

  // Student panel rotation
  late _StudentPersona _currentPersona;
  Timer? _personaTimer;
  int _personaIndex = 0;

  late AnimationController _fadeController;
  late AnimationController _panelController;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _panelController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _controllerListener = () => setState(() {});
    _controller.addListener(_controllerListener);
    _personaIndex = _random.nextInt(10);
    _currentPersona = _buildPersona(_personaIndex);
    _panelController.value = 1.0; // Start visible
    _startPersonaRotation();
    _startHintAnimation();
  }

  @override
  void dispose() {
    _cycleGeneration++;
    _animationTimer?.cancel();
    _personaTimer?.cancel();
    _controller.removeListener(_controllerListener);
    _controller.dispose();
    _focusNode.dispose();
    _fadeController.dispose();
    _panelController.dispose();
    super.dispose();
  }

  _StudentPersona _buildPersona(int index) {
    final names = _studentNames[widget.language] ?? _studentNames['en']!;
    final subjects = Translations.localizedSubjects[widget.language] ??
        Translations.localizedSubjects['en'] ??
        const ['Math', 'Science', 'History'];
    return _StudentPersona(
      assetPath: 'assets/students/student-${index + 1}.webp',
      name: names[index % names.length],
      subject: subjects[_random.nextInt(subjects.length)],
    );
  }

  void _startPersonaRotation() {
    _personaTimer = Timer.periodic(const Duration(milliseconds: 2500), (_) {
      if (!mounted) return;
      // Fade out
      _panelController.reverse().then((_) {
        if (!mounted) return;
        _personaIndex = (_personaIndex + 1) % 10;
        setState(() => _currentPersona = _buildPersona(_personaIndex));
        // Fade in
        _panelController.forward();
      });
    });
  }

  void _startHintAnimation() {
    if (_isAnimating) return;
    _isAnimating = true;
    _cycleGeneration++;
    unawaited(_runCycle(_cycleGeneration));
  }

  void _stopHintAnimation() {
    _isAnimating = false;
    _cycleGeneration++;
    _animationTimer?.cancel();
    _animationTimer = null;
  }

  bool _isStale(int gen) => !mounted || _cycleGeneration != gen;

  Future<void> _runCycle(int gen) async {
    _animationTimer?.cancel();
    if (_isStale(gen)) return;

    final subjects = Translations.localizedSubjects[widget.language] ??
        Translations.localizedSubjects['en'] ??
        const ['Math', 'Science', 'History'];
    final subject = subjects[_random.nextInt(subjects.length)];
    final textToType = '$subject...';

    // Type forward
    for (int i = 0; i <= textToType.length; i++) {
      if (_isStale(gen)) return;
      setState(() => _hintText = textToType.substring(0, i));
      await Future.delayed(AppConstants.hintTypingDelay);
    }
    if (_isStale(gen)) return;

    await Future.delayed(AppConstants.hintPauseDelay);

    // Type backward
    for (int i = textToType.length; i >= 0; i--) {
      if (_isStale(gen)) return;
      setState(() => _hintText = textToType.substring(0, i));
      await Future.delayed(AppConstants.hintEraseDelay);
    }

    if (_isStale(gen)) return;
    _animationTimer = Timer(
      AppConstants.hintBetweenDelay,
      () => _runCycle(gen),
    );
  }

  void _handleSubmit() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    FocusScope.of(context).unfocus();
    _stopHintAnimation();
    _personaTimer?.cancel();
    widget.onSubmit(text);
  }

  @override
  Widget build(BuildContext context) {
    final hasText = _controller.text.trim().isNotEmpty;
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final screenHeight = MediaQuery.of(context).size.height;
    final overlap = keyboardHeight > 0
        ? max(0.0, keyboardHeight - screenHeight / 2 + 250)
        : 0.0;

    return FadeTransition(
      opacity: _fadeController,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                transform: Matrix4.translationValues(0, -overlap, 0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Rotating student panel
                  _buildStudentPanel(),
                  const SizedBox(height: 28),
                  // Title
                  Text(
                    widget.t('hook_title'),
                    style: AppTheme.headingLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  // Subtitle
                  Text(
                    widget.t('hook_subtitle'),
                    style: AppTheme.bodySmall.copyWith(
                      color: AppTheme.textTertiary,
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  // Text field with typewriter hint
                  Container(
                    decoration: GlassDecoration.standard(),
                    child: TextField(
                      controller: _controller,
                      focusNode: _focusNode,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _handleSubmit(),
                      style: AppTheme.bodyLarge.copyWith(
                        color: AppTheme.textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: _hintText.isEmpty ? '...' : _hintText,
                        hintStyle: AppTheme.bodyLarge.copyWith(
                          color: AppTheme.textDisabled,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                    ),
                  ),
                  // Error message
                  if (widget.errorMessage != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      widget.t(widget.errorMessage!),
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.primaryRed,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: 20),
                  // Generate button
                  SizedBox(
                    width: double.infinity,
                    height: AppTheme.buttonHeight,
                    child: AnimatedOpacity(
                      opacity: hasText ? 1.0 : 0.4,
                      duration: AppTheme.animationFast,
                      child: ElevatedButton(
                        onPressed: hasText ? _handleSubmit : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryCyan,
                          foregroundColor:
                              AppTheme.isDark ? Colors.black : Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusMedium),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          widget.t('hook_generate'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: keyboardHeight > 0 ? 0 : 120),
                ],
              ),
            ),
            ),
            // Skip button pinned to bottom
            if (widget.onSkip != null && keyboardHeight == 0)
              Positioned(
                left: 0,
                right: 0,
                bottom: 32,
                child: Center(
                  child: GestureDetector(
                    onTap: widget.onSkip,
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        widget.t('hook_skip'),
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.textTertiary.withValues(alpha: 0.5),
                        ),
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

  /// Gradient colors that rotate with each student.
  static const _gradientPairs = [
    [Color(0xFF4FC3F7), Color(0xFFAB47BC)], // cyan → purple
    [Color(0xFF66BB6A), Color(0xFF29B6F6)], // green → cyan
    [Color(0xFFFFB74D), Color(0xFFFF7043)], // amber → orange
    [Color(0xFFEC407A), Color(0xFFAB47BC)], // pink → purple
    [Color(0xFF42A5F5), Color(0xFF26C6DA)], // blue → teal
  ];

  Widget _buildStudentPanel() {
    final persona = _currentPersona;
    final nameStudies = widget.t('hook_studies_prefix')
        .replaceAll('{name}', persona.name);
    final gradientColors =
        _gradientPairs[_personaIndex % _gradientPairs.length];

    return FadeTransition(
      opacity: _panelController,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Circular avatar
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppTheme.primaryCyan.withValues(alpha: 0.3),
                width: 2,
              ),
            ),
            child: ClipOval(
              child: Image.asset(
                persona.assetPath,
                width: 52,
                height: 52,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 14),
          // Name + subject
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                nameStudies,
                style: AppTheme.bodyMedium.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              ShaderMask(
                shaderCallback: (bounds) => LinearGradient(
                  colors: [gradientColors[0], gradientColors[1]],
                ).createShader(bounds),
                child: Text(
                  persona.subject,
                  style: AppTheme.headingSmall.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
