import 'package:flutter/material.dart';

class ResponsiveFlexible extends StatelessWidget {
  const ResponsiveFlexible({
    super.key,
    required this.child,
    this.flex = 1,
  });

  final Widget child;
  final int flex;

  @override
  Widget build(BuildContext context) => Flexible(flex: flex, child: child);
}
