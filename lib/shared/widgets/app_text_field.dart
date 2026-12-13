import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/extensions/context_extensions.dart';
import '../../core/helpers/formatters.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// Labelled text field (label above the input, like the Figma forms).
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.required = false,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.onChanged,
    this.maxLines = 1,
    this.maxLength,
    this.prefix,
    this.suffix,
    this.prefixIcon,
    this.prefixText,
    this.readOnly = false,
    this.onTap,
    this.inputFormatters,
    this.initialValue,
    this.obscureText = false,
    this.autofocus = false,
    this.textAlign,
    this.counterText,
  });

  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final bool required;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final int maxLines;
  final int? maxLength;
  final Widget? prefix;
  final Widget? suffix;
  final IconData? prefixIcon;

  /// Fixed text shown before the input (e.g. `+971`), always visible.
  final String? prefixText;
  final bool readOnly;
  final VoidCallback? onTap;
  final List<TextInputFormatter>? inputFormatters;
  final String? initialValue;
  final bool obscureText;
  final bool autofocus;
  final TextAlign? textAlign;
  final String? counterText;

  @override
  Widget build(BuildContext context) {
    final field = TextFormField(
      controller: controller,
      initialValue: controller == null ? initialValue : null,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      validator: validator ??
          (required
              ? (v) => (v == null || v.trim().isEmpty)
                  ? context.l10n.fieldRequired
                  : null
              : null),
      onChanged: onChanged,
      maxLines: maxLines,
      maxLength: maxLength,
      readOnly: readOnly,
      onTap: onTap,
      obscureText: obscureText,
      autofocus: autofocus,
      textAlign: textAlign ?? TextAlign.start,
      inputFormatters: inputFormatters,
      cursorColor: AppColors.primary,
      style: AppTextStyles.input,
      decoration: InputDecoration(
        hintText: hint,
        prefix: prefix,
        suffixIcon: suffix,
        counterText: counterText ?? (maxLength == null ? null : ''),
        prefixIcon: prefixText != null
            ? Padding(
                padding: const EdgeInsetsDirectional.only(start: 14, end: 6),
                child: Text(prefixText!, style: AppTextStyles.input),
              )
            : prefixIcon == null
                ? null
                : Icon(prefixIcon, size: 20, color: AppColors.grey500),
        prefixIconConstraints: prefixText != null
            ? const BoxConstraints(minWidth: 0, minHeight: 0)
            : null,
      ),
    );

    if (label == null) return field;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(bottom: 8),
          child: Text.rich(
            TextSpan(
              text: label,
              style: context.textTheme.labelLarge?.copyWith(
                fontSize: 13,
                color: AppColors.black,
              ),
              children: [
                if (required)
                  const TextSpan(
                    text: ' *',
                    style: TextStyle(color: AppColors.error),
                  ),
              ],
            ),
          ),
        ),
        field,
      ],
    );
  }
}

/// UAE mobile number field with a fixed `+971` prefix.
class PhoneField extends StatelessWidget {
  const PhoneField({
    super.key,
    required this.controller,
    this.label,
    this.validator,
    this.onChanged,
    this.textInputAction,
  });

  final TextEditingController controller;
  final String? label;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    // Stored numbers arrive as +9715…; the field shows only the local part.
    final local = UaeMobileInputFormatter.localDigits(controller.text);
    if (local != controller.text) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (controller.text != local) controller.text = local;
      });
    }
    return Directionality(
      textDirection: TextDirection.ltr,
      child: AppTextField(
        controller: controller,
        label: label,
        hint: '5X XXX XXXX',
        required: true,
        keyboardType: TextInputType.phone,
        textInputAction: textInputAction,
        onChanged: onChanged,
        validator: validator ??
            (v) => Formatters.isValidUaeMobile(v ?? '')
                ? null
                : context.l10n.invalidPhone,
        prefixText: '+971',
        inputFormatters: const [UaeMobileInputFormatter()],
      ),
    );
  }
}
