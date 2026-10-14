import 'package:flutter/material.dart';

class BasePinTextFormField extends StatelessWidget {
  const BasePinTextFormField({
    super.key,
    this.length = 6,
    this.onChanged,
    this.onSubmitted,
    this.onPaste,
    this.onCompleted,
    this.enabled = true,
    this.validator,
  });

  final int length;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onPaste;
  final ValueChanged<String>? onCompleted;
  final bool enabled;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return TextField(
      enabled: enabled,
      maxLength: length,
      decoration: const InputDecoration(counterText: ''),
      onChanged: onChanged,
      onSubmitted: onSubmitted,
    );
  }
}
