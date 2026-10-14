import 'package:flutter/material.dart';

class BaseBottomSheet extends StatelessWidget {
  const BaseBottomSheet({
    super.key,
    required this.child,
    this.showDragHandle = false,
    this.shadow = false,
  });

  final Widget child;
  final bool showDragHandle;
  final dynamic shadow;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: shadow == true ? 8 : 0,
      child: child,
    );
  }
}
