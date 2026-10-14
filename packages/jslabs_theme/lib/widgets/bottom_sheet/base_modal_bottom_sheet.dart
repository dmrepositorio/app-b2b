import 'package:flutter/material.dart';

class BaseModalBottomSheet extends StatelessWidget {
  const BaseModalBottomSheet({
    super.key,
    this.icon,
    this.title,
    this.subtitle,
    required this.child,
    this.isLoading = false,
    this.showDragHandle = false,
    this.maxWidth,
    this.closeButton = false,
    this.topPadding,
    this.trailing,
    this.flex,
    this.shadow,
    this.svgIcon,
    this.subtitleWidget,
  });

  final IconData? icon;
  final dynamic title;
  final dynamic subtitle;
  final Widget child;
  final bool isLoading;
  final bool showDragHandle;
  final double? maxWidth;
  final bool closeButton;
  final dynamic topPadding;
  final Widget? trailing;
  final int? flex;
  final dynamic shadow;
  final Widget? svgIcon;
  final Widget? subtitleWidget;

  @override
  Widget build(BuildContext context) {
    final top = topPadding is bool
        ? ((topPadding as bool) ? 16.0 : 0.0)
        : (topPadding as double? ?? 0.0);

    return Padding(
      padding: EdgeInsets.only(
        top: top,
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showDragHandle)
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          if (title != null || svgIcon != null)
            ListTile(
              leading: svgIcon ?? (icon != null ? Icon(icon) : null),
              title: title != null
                  ? (title is Widget ? title as Widget : Text(title.toString()))
                  : null,
              subtitle: subtitleWidget ??
                  (subtitle is Widget
                      ? subtitle as Widget
                      : (subtitle != null ? Text(subtitle.toString()) : null)),
              trailing: closeButton
                  ? IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    )
                  : trailing,
            ),
          if (isLoading) const LinearProgressIndicator(),
          Flexible(child: SingleChildScrollView(child: child)),
        ],
      ),
    );
  }
}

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
