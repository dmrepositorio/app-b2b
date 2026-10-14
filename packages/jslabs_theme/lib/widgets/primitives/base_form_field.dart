import 'package:flutter/material.dart';

class BaseFormField extends StatelessWidget {
  const BaseFormField({
    super.key,
    this.label,
    this.labelText,
    this.hintText,
    this.initialValue,
    this.child,
    this.field,
    this.isRequired = false,
    this.validator,
    this.readOnly = false,
    this.onTap,
    this.textHeight,
    this.suffixIcon,
    this.prefixIcon,
    this.enabled = true,
    this.subTitle,
    this.subtitle,
    this.trailing,
    this.maxLines,
    this.minLines,
    this.style,
    this.hintStyle,
    this.textAlign,
    this.inputFormatters,
    this.onChanged,
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.decoration,
    this.showDetails,
    this.flex,
    this.height,
    this.width,
    this.topPadding,
    this.subtitleWidget,
    this.svgIcon,
    this.closeButton,
    this.automaticallyHide,
    this.showOverlay,
    this.overlayChildren,
    this.overlayChild,
    this.overlayPosition,
    this.dropdownWidth,
    this.dropdownController,
    this.dropdownLink,
  });

  final String? label;
  final String? labelText;
  final String? hintText;
  final String? initialValue;
  final Widget? child;
  final Widget? field;
  final bool isRequired;
  final String? Function(String?)? validator;
  final bool readOnly;
  final VoidCallback? onTap;
  final double? textHeight;
  final dynamic suffixIcon;
  final dynamic prefixIcon;
  final bool enabled;
  final String? subTitle;
  final Widget? subtitle;
  final Widget? trailing;
  final int? maxLines;
  final int? minLines;
  final TextStyle? style;
  final TextStyle? hintStyle;
  final TextAlign? textAlign;
  final List<dynamic>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final bool autofocus;
  final dynamic decoration;
  final bool? showDetails;
  final int? flex;
  final double? height;
  final double? width;
  final double? topPadding;
  final Widget? subtitleWidget;
  final Widget? svgIcon;
  final bool? closeButton;
  final bool? automaticallyHide;
  final bool? showOverlay;
  final List<Widget>? overlayChildren;
  final Widget? overlayChild;
  final dynamic overlayPosition;
  final double? dropdownWidth;
  final dynamic dropdownController;
  final dynamic dropdownLink;

  @override
  Widget build(BuildContext context) {
    final text = labelText ?? label ?? '';
    if (child != null || field != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (text.isNotEmpty) Text(text, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          child ?? field!,
        ],
      );
    }

    Widget? suffix;
    if (suffixIcon is IconData) {
      suffix = Icon(suffixIcon as IconData);
    } else if (suffixIcon is Widget) {
      suffix = suffixIcon as Widget;
    }

    return TextFormField(
      controller: controller,
      initialValue: initialValue,
      readOnly: readOnly,
      enabled: enabled,
      onTap: onTap,
      validator: validator,
      maxLines: maxLines ?? 1,
      minLines: minLines,
      style: style,
      textAlign: textAlign ?? TextAlign.start,
      onChanged: onChanged,
      focusNode: focusNode,
      autofocus: autofocus,
      decoration: InputDecoration(
        labelText: text.isEmpty ? null : text,
        hintText: hintText,
        hintStyle: hintStyle,
        prefixIcon: prefixIcon is IconData
            ? Icon(prefixIcon as IconData)
            : prefixIcon as Widget?,
        suffixIcon: suffix,
      ),
    );
  }
}
