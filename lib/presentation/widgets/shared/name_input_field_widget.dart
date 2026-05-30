import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/app_theme.dart';

/// Reusable styled name input field.
///
/// Provides consistent styling for name inputs across the app
/// (onboarding, profile editing, etc.).
class NameInputField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final bool isRequired;
  final bool enabled;
  final FocusNode? focusNode;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onEditingComplete;
  final int maxLength;
  final TextAlign textAlign;

  const NameInputField({
    super.key,
    required this.controller,
    required this.hint,
    this.isRequired = false,
    this.enabled = true,
    this.focusNode,
    this.textInputAction = TextInputAction.next,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.maxLength = 30,
    this.textAlign = TextAlign.start,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: AppTheme.borderRadiusLarge,
        border: Border.all(
          color: AppTheme.textDisabled.withValues(alpha: 0.1),
        ),
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        enabled: enabled,
        textInputAction: textInputAction,
        textAlign: textAlign,
        textCapitalization: TextCapitalization.words,
        maxLength: maxLength,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[\p{L}\s]', unicode: true)),
          _CapitalizeFirstLetterFormatter(),
        ],
        style: AppTheme.bodyMedium.copyWith(
          color: AppTheme.textPrimary,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: AppTheme.bodyMedium.copyWith(
            color: AppTheme.textDisabled,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          counterText: '',
        ),
        onEditingComplete: onEditingComplete,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
      ),
    );
  }
}

/// Formatter that capitalizes the first letter of each word
class _CapitalizeFirstLetterFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue;

    final words = newValue.text.split(' ');
    final capitalizedWords = words.map((word) {
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).toList();

    final newText = capitalizedWords.join(' ');

    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(
        offset: newValue.selection.end.clamp(0, newText.length),
      ),
    );
  }
}

/// Row of first name and last name inputs
class NameInputRow extends StatelessWidget {
  final TextEditingController firstNameController;
  final TextEditingController lastNameController;
  final String firstNameHint;
  final String lastNameHint;
  final bool enabled;
  final FocusNode? firstNameFocusNode;
  final FocusNode? lastNameFocusNode;
  final VoidCallback? onLastNameSubmitted;
  final TextAlign textAlign;

  const NameInputRow({
    super.key,
    required this.firstNameController,
    required this.lastNameController,
    required this.firstNameHint,
    required this.lastNameHint,
    this.enabled = true,
    this.firstNameFocusNode,
    this.lastNameFocusNode,
    this.onLastNameSubmitted,
    this.textAlign = TextAlign.start,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: NameInputField(
            controller: firstNameController,
            hint: firstNameHint,
            isRequired: true,
            enabled: enabled,
            focusNode: firstNameFocusNode,
            textInputAction: TextInputAction.next,
            textAlign: textAlign,
            onEditingComplete: lastNameFocusNode != null
                ? () => lastNameFocusNode!.requestFocus()
                : null,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: NameInputField(
            controller: lastNameController,
            hint: lastNameHint,
            enabled: enabled,
            focusNode: lastNameFocusNode,
            textInputAction: TextInputAction.done,
            textAlign: textAlign,
            onSubmitted: onLastNameSubmitted != null
                ? (_) => onLastNameSubmitted!()
                : null,
          ),
        ),
      ],
    );
  }
}
