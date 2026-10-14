import 'package:flutter/material.dart';
import 'package:jslabs_theme/widgets/primitives/base_overlay.dart';

class BaseOverlayV2 extends StatefulWidget {
  const BaseOverlayV2({
    super.key,
    this.child,
    this.overlayChild,
    this.overlayChildren,
    this.showOverlay,
    required this.builder,
  });

  final Widget? child;
  final Widget? overlayChild;
  final List<Widget>? overlayChildren;
  final bool? showOverlay;
  final Widget Function(BuildContext context, OverlayDropdownController controller, Widget? child) builder;

  @override
  State<BaseOverlayV2> createState() => _BaseOverlayV2State();
}

class _BaseOverlayV2State extends State<BaseOverlayV2> {
  final _controller = OverlayDropdownController();

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        widget.builder(context, _controller, widget.child),
        if (widget.overlayChild != null) widget.overlayChild!,
        ...?widget.overlayChildren,
      ],
    );
  }
}
