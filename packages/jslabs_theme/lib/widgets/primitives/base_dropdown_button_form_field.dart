import 'package:flutter/material.dart';

class BaseDropdownButtonFormField<T> extends StatelessWidget {
  const BaseDropdownButtonFormField({
    super.key,
    this.labelText,
    this.hintText,
    this.validator,
    this.value,
    this.items,
    this.onChanged,
    this.enabled = true,
    this.decoration,
    this.filled = false,
    this.overflow,
  });

  final String? labelText;
  final String? hintText;
  final String? Function(T?)? validator;
  final T? value;
  final List<DropdownMenuItem<T>>? items;
  final ValueChanged<T?>? onChanged;
  final bool enabled;
  final InputDecoration? decoration;
  final bool filled;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      decoration: decoration ??
          InputDecoration(
            labelText: labelText,
            hintText: hintText,
            filled: filled,
          ),
      value: value,
      items: items,
      onChanged: enabled ? onChanged : null,
      validator: validator,
      isExpanded: overflow == TextOverflow.ellipsis,
    );
  }
}
