import 'package:flutter/material.dart';

class BaseButton extends StatelessWidget {
  const BaseButton({
    super.key,
    required this.child,
    this.onPressed,
    this.onTap,
    this.expands = true,
    this.filled = true,
    this.borderRadius = 8,
    this.color,
    this.height,
    this.width,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final VoidCallback? onTap;
  final bool expands;
  final bool filled;
  final double borderRadius;
  final Color? color;
  final double? height;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final style = filled
        ? FilledButton.styleFrom(
            backgroundColor: color,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(borderRadius),
            ),
          )
        : OutlinedButton.styleFrom(
            foregroundColor: color ?? Theme.of(context).colorScheme.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(borderRadius),
            ),
          );
    final button = filled
        ? FilledButton(onPressed: onPressed ?? onTap, style: style, child: child)
        : OutlinedButton(onPressed: onPressed ?? onTap, style: style, child: child);
    return expands
        ? SizedBox(width: width ?? double.infinity, height: height, child: button)
        : SizedBox(height: height, width: width, child: button);
  }
}
