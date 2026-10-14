import 'package:flutter/material.dart';

class ResponsiveBuilder extends StatelessWidget {
  const ResponsiveBuilder({
    super.key,
    this.child,
    this.label,
    this.labelText,
    this.initialValue,
    this.hintText,
    this.title,
    this.subTitle,
    this.subtitle,
    this.message,
    this.icon,
    this.value,
    this.onTap,
    this.onPressed,
    this.onChanged,
    this.onConfirm,
    this.onSubmitted,
    this.onPaste,
    this.field,
    this.decoration,
    this.validator,
    this.prefixIcon,
    this.suffixIcon,
    this.suffixWidget,
    this.suffixIconConstraints,
    this.items,
    this.width,
    this.height,
    this.borderRadius,
    this.borderColor,
    this.borderWidth,
    this.backgroundColor,
    this.color,
    this.padding,
    this.margin,
    this.expands,
    this.filled,
    this.enabled,
    this.readOnly,
    this.dense,
    this.horizontal,
    this.large,
    this.compact,
    this.mobileChild,
    this.desktopChild,
    this.overlayChild,
    this.overlayChildren,
    this.overlayPosition,
    this.dropdownWidth,
    this.dropdownController,
    this.dropdownLink,
    this.imageUrl,
    this.imageUrls,
    this.imageIndex,
    this.imagePreview,
    this.assetAlternative,
    this.inputFormatters,
    this.maxLines,
    this.minLines,
    this.maxLength,
    this.maxWidth,
    this.text,
    this.textAlign,
    this.textHeight,
    this.style,
    this.hintStyle,
    this.strokeWidth,
    this.isSelected,
    this.isVisible,
    this.initiallyExpanded,
    this.showDragHandle,
    this.showHoverEffect,
    this.showOverlay,
    this.showDetails,
    this.shouldCenter,
    this.autofocus,
    this.autoSize,
    this.automaticallyHide,
    this.badgeCount,
    this.builder,
    this.flex,
    this.length,
    this.overflow,
    this.shadow,
    this.topPadding,
    this.trailing,
    this.subtitleWidget,
    this.closeButton,
    this.svgIcon,
    this.controller,
    this.type,
    this.onRefresh,
    this.isLoading,
    this.isRequired,

  });

  final Widget? child;
  final String? label;
  final String? labelText;
  final String? initialValue;
  final String? hintText;
  final String? title;
  final String? subTitle;
  final Widget? subtitle;
  final String? message;
  final IconData? icon;
  final dynamic value;
  final VoidCallback? onTap;
  final VoidCallback? onPressed;
  final ValueChanged<dynamic>? onChanged;
  final VoidCallback? onConfirm;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onPaste;
  final dynamic field;
  final InputDecoration? decoration;
  final String? Function(String?)? validator;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final Widget? suffixWidget;
  final BoxConstraints? suffixIconConstraints;
  final List<dynamic>? items;
  final double? width;
  final double? height;
  final double? borderRadius;
  final Color? borderColor;
  final double? borderWidth;
  final Color? backgroundColor;
  final Color? color;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final bool? expands;
  final bool? filled;
  final bool? enabled;
  final bool? readOnly;
  final bool? dense;
  final bool? horizontal;
  final Widget? large;
  final Widget? compact;
  final Widget? mobileChild;
  final Widget? desktopChild;
  final Widget? overlayChild;
  final List<Widget>? overlayChildren;
  final dynamic overlayPosition;
  final double? dropdownWidth;
  final dynamic dropdownController;
  final String? dropdownLink;
  final String? imageUrl;
  final List<String>? imageUrls;
  final int? imageIndex;
  final Widget? imagePreview;
  final dynamic assetAlternative;
  final List<dynamic>? inputFormatters;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final double? maxWidth;
  final String? text;
  final TextAlign? textAlign;
  final double? textHeight;
  final TextStyle? style;
  final TextStyle? hintStyle;
  final double? strokeWidth;
  final bool? isSelected;
  final bool? isVisible;
  final bool? initiallyExpanded;
  final bool? showDragHandle;
  final bool? showHoverEffect;
  final bool? showOverlay;
  final bool? showDetails;
  final bool? shouldCenter;
  final bool? autofocus;
  final bool? autoSize;
  final bool? automaticallyHide;
  final int? badgeCount;
  final Widget Function(BuildContext)? builder;
  final int? flex;
  final int? length;
  final TextOverflow? overflow;
  final double? shadow;
  final double? topPadding;
  final Widget? trailing;
  final Widget? subtitleWidget;
  final bool? closeButton;
  final Widget? svgIcon;
  final dynamic controller;
  final dynamic type;
  final VoidCallback? onRefresh;
  final bool? isLoading;
  final bool? isRequired;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width; if (w >= 1024 && large != null) return large!; if (w >= 600 && desktopChild != null) return desktopChild!; if (mobileChild != null) return mobileChild!; return child ?? const SizedBox.shrink();
  }
}
