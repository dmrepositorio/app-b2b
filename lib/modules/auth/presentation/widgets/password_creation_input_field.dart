import 'package:jslabs_theme/widgets/primitives/base_password_visibility_button.dart';
import 'package:jslabs_theme/widgets/primitives/base_text_form_field.dart';
import 'package:flutter/material.dart';

class PasswordCreationInputField extends StatefulWidget {
  final String labelText;
  final String hintText;
  final Function(String value)? onChanged;
  final Function(String value)? onFieldSubmitted;
  final String? Function(String? value)? validator;
  final TextEditingController controller;

  const PasswordCreationInputField({
    super.key,
    required this.labelText,
    required this.hintText,
    required this.controller,
    this.onChanged,
    this.onFieldSubmitted,
    this.validator,
  });

  @override
  PasswordCreationInputFieldState createState() =>
      PasswordCreationInputFieldState();
}

class PasswordCreationInputFieldState
    extends State<PasswordCreationInputField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return BaseTextFormField(
      labelText: widget.labelText,
      hintText: widget.hintText,
      validator: widget.validator,
      controller: widget.controller,
      obscureText: _obscureText,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onFieldSubmitted,
      maxLines: 1,
      decoration: BaseTextFormFieldDecorationType.outlined,
      suffixWidget: BasePasswordVisibilityButton(
        isVisible: !_obscureText,
        onPressed: () {
          setState(() {
            _obscureText = !_obscureText;
          });
        },
      ),
    );
  }
}
