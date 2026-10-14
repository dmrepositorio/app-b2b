import 'package:flutter/material.dart';
import 'package:jslabs_theme/widgets/primitives/base_overlay.dart';

class BaseOverlay extends StatelessWidget {
  const BaseOverlay({
    super.key,
    this.child,
    this.overlayChild,
    this.overlayChildren,
    this.overlayPosition,
    this.dropdownWidth,
    this.dropdownController,
    this.dropdownLink,
    this.showOverlay,
  });

  final Widget? child;
  final Widget? overlayChild;
  final List<Widget>? overlayChildren;
  final OverlayPosition? overlayPosition;
  final double? dropdownWidth;
  final dynamic dropdownController;
  final dynamic dropdownLink;
  final bool? showOverlay;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (child != null) child!,
        if (overlayChild != null) overlayChild!,
        ...?overlayChildren,
      ],
    );
  }
}

class OverlayDropdownController {
  bool isOpen = false;
  void open() => isOpen = true;
  void close() => isOpen = false;
}

enum OverlayPosition { left, right, top, bottom, center }
