import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tokens/bkd_typography.dart';

/// A labelled text field with the theme's border, error and helper treatment.
class BkdTextField extends StatelessWidget {
  const BkdTextField({
    super.key,
    this.controller,
    this.initialValue,
    this.label,
    this.hint,
    this.helperText,
    this.errorText,
    this.prefixIcon,
    this.suffix,
    this.suffixText,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.maxLines = 1,
    this.minLines,
    this.textAlign = TextAlign.start,
    this.style,
    this.focusNode,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.autocorrect = true,
    this.onTap,
    this.onChanged,
    this.onSubmitted,
    this.validator,
    this.autovalidateMode,
  });

  final TextEditingController? controller;
  final String? initialValue;
  final String? label;
  final String? hint;
  final String? helperText;
  final String? errorText;
  final Widget? prefixIcon;
  final Widget? suffix;
  final String? suffixText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final bool obscureText;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final int maxLines;
  final int? minLines;
  final TextAlign textAlign;
  final TextStyle? style;
  final FocusNode? focusNode;
  final TextCapitalization textCapitalization;

  /// The platform autofill categories; e.g. [AutofillHints.email].
  final Iterable<String>? autofillHints;

  /// Overrides the platform's spelling hints; a name or an email turns them
  /// off, where a search field keeps them on.
  final bool autocorrect;

  /// A tap on the field, for a read-only picker that opens a sheet.
  final VoidCallback? onTap;

  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FormFieldValidator<String>? validator;
  final AutovalidateMode? autovalidateMode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return TextFormField(
      controller: controller,
      initialValue: controller == null ? initialValue : null,
      focusNode: focusNode,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      inputFormatters: inputFormatters,
      obscureText: obscureText,
      enabled: enabled,
      readOnly: readOnly,
      autofocus: autofocus,
      maxLines: maxLines,
      minLines: minLines,
      textAlign: textAlign,
      style: style ?? theme.textTheme.bodyLarge,
      textCapitalization: textCapitalization,
      autofillHints: autofillHints,
      autocorrect: autocorrect,
      onTap: onTap,
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted,
      validator: validator,
      autovalidateMode: autovalidateMode,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        helperText: helperText,
        errorText: errorText,
        prefixIcon: prefixIcon,
        suffix:
            suffix ??
            (suffixText == null
                ? null
                : Text(
                    suffixText!,
                    style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                  )),
      ),
    );
  }
}

/// The numeric shape a field expects; the keyboard and figures follow it.
enum BkdNumericKind { money, quantity, rate }

/// A text field for amounts, quantities and rates.
///
/// It accepts only digits, separators and a sign, aligns the value to the
/// reading edge and uses tabular figures. Parsing and precision checks stay in
/// the feature that knows the [BkdNumericKind]'s rules; this widget only makes
/// the input hard to mistype.
class BkdNumericField extends StatelessWidget {
  const BkdNumericField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.helperText,
    this.errorText,
    this.kind = BkdNumericKind.money,
    this.suffixText,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.focusNode,
    this.onTap,
    this.onChanged,
    this.onSubmitted,
    this.validator,
  });

  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final String? helperText;
  final String? errorText;
  final BkdNumericKind kind;
  final String? suffixText;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final FocusNode? focusNode;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BkdTextField(
      controller: controller,
      label: label,
      hint: hint,
      helperText: helperText,
      errorText: errorText,
      suffixText: suffixText,
      enabled: enabled,
      readOnly: readOnly,
      autofocus: autofocus,
      focusNode: focusNode,
      onTap: onTap,
      keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
      textInputAction: TextInputAction.next,
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,،٫\-]'))],
      textAlign: TextAlign.end,
      style: BkdTypography.numeric(theme.textTheme.bodyLarge!),
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      validator: validator,
    );
  }
}
