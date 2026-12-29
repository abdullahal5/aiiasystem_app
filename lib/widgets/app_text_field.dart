import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'field_card.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.hint,
    this.variant = FieldVariant.light,
    this.controller,
    this.initialValue,
    this.onChanged,
    this.obscureText = false,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.validator,
    this.onSubmitted,
    this.trailing,
    this.lines = 1,
    this.maxLength,
  });

  final String label;
  final String hint;
  final FieldVariant variant;
  final TextEditingController? controller;
  final String? initialValue;
  final ValueChanged<String>? onChanged;
  final bool obscureText;
  final bool autofocus;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onSubmitted;
  final Widget? trailing;

  /// More than one makes a text area.
  final int lines;
  final int? maxLength;

  @override
  Widget build(BuildContext context) {
    final style = switch (variant) {
      FieldVariant.light => AppText.fieldInput,
      FieldVariant.strong => AppText.fieldValue,
    };
    return FieldCard(
      label: label,
      variant: variant,
      trailing: trailing,
      child: Semantics(
        label: label,
        child: TextFormField(
          controller: controller,
          initialValue: initialValue,
          onChanged: onChanged,
          obscureText: obscureText,
          autofocus: autofocus,
          autocorrect: false,
          enableSuggestions: !obscureText,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          textCapitalization: textCapitalization,
          autofillHints: autofillHints,
          validator: validator,
          onFieldSubmitted: onSubmitted,
          minLines: lines,
          maxLines: lines,
          maxLength: maxLength,
          style: style,
          cursorColor: AppColors.primary,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppText.fieldInput.copyWith(
              color: AppColors.hint,
              fontSize: style.fontSize,
            ),
            isCollapsed: true,
            contentPadding: const EdgeInsets.symmetric(vertical: 4),
            border: InputBorder.none,
          ),
        ),
      ),
    );
  }
}
