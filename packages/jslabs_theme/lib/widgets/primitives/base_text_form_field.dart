import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum BaseTextFormFieldDecorationType { outlined, filled, underline }

class BaseTextFormField extends StatelessWidget {
  const BaseTextFormField({
    super.key,
    this.controller,
    this.hintText,
    this.labelText,
    this.prefixIcon,
    this.suffixIcon,
    this.suffixWidget,
    this.suffixIconConstraints,
    this.obscureText = false,
    this.keyboardType,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.onSubmitted,
    this.readOnly = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.initialValue,
    this.enabled = true,
    this.textInputAction,
    this.focusNode,
    this.autovalidateMode,
    this.decoration,
    this.inputFormatters,
    this.style,
    this.hintStyle,
    this.textHeight,
    this.onTap,
    this.autofocus = false,
  });

  final TextEditingController? controller;
  final String? hintText;
  final String? labelText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final Widget? suffixWidget;
  final BoxConstraints? suffixIconConstraints;
  final bool obscureText;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final ValueChanged<String>? onSubmitted;
  final bool readOnly;
  final int maxLines;
  final int? minLines;
  final int? maxLength;
  final String? initialValue;
  final bool enabled;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final AutovalidateMode? autovalidateMode;
  final BaseTextFormFieldDecorationType? decoration;
  final List<TextInputFormatter>? inputFormatters;
  final TextStyle? style;
  final TextStyle? hintStyle;
  final double? textHeight;
  final VoidCallback? onTap;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final inputDecoration = switch (decoration) {
      BaseTextFormFieldDecorationType.filled => InputDecoration(
          filled: true,
          hintText: hintText,
          labelText: labelText,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon ?? suffixWidget,
        ),
      BaseTextFormFieldDecorationType.underline => InputDecoration(
          hintText: hintText,
          labelText: labelText,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon ?? suffixWidget,
          border: const UnderlineInputBorder(),
        ),
      _ => InputDecoration(
          hintText: hintText,
          labelText: labelText,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon ?? suffixWidget,
          border: const OutlineInputBorder(),
        ),
    };

    return TextFormField(
      controller: controller,
      decoration: inputDecoration,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      onChanged: onChanged,
      onFieldSubmitted: onFieldSubmitted ?? onSubmitted,
      readOnly: readOnly,
      maxLines: maxLines,
      minLines: minLines,
      maxLength: maxLength,
      initialValue: initialValue,
      enabled: enabled,
      textInputAction: textInputAction,
      focusNode: focusNode,
      autovalidateMode: autovalidateMode,
      inputFormatters: inputFormatters,
      style: style,
      onTap: onTap,
      autofocus: autofocus,
    );
  }
}
