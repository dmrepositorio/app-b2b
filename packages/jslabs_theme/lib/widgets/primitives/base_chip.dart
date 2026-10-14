import 'package:flutter/material.dart';

class BaseChip extends StatelessWidget {
  const BaseChip({
    super.key,
    this.label,
    this.text,
    this.title,
    this.icon,
    this.isSelected = false,
    this.showHoverEffect = false,
    this.compact = false,
    this.filled = false,
    this.onTap,
    this.color,
    this.backgroundColor,
    this.badgeCount,
  });

  final String? label;
  final String? text;
  final String? title;
  final IconData? icon;
  final bool isSelected;
  final bool showHoverEffect;
  final bool compact;
  final bool filled;
  final VoidCallback? onTap;
  final Color? color;
  final Color? backgroundColor;
  final int? badgeCount;

  @override
  Widget build(BuildContext context) {
    return InputChip(
      label: Text(label ?? text ?? title ?? ''),
      avatar: icon != null ? Icon(icon, size: compact ? 16 : 18) : null,
      selected: isSelected,
      onPressed: onTap,
      backgroundColor: backgroundColor,
    );
  }
}
