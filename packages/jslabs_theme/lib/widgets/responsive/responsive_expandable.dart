import 'package:flutter/material.dart';

class ResponsiveExpandable extends StatelessWidget {
  const ResponsiveExpandable({
    super.key,
    required this.child,
    this.expands = false,
    this.flex = 1,
  });

  final Widget child;
  final bool expands;
  final int flex;

  @override
  Widget build(BuildContext context) {
    if (expands || flex > 0) {
      return Expanded(flex: flex, child: child);
    }
    return child;
  }
}
