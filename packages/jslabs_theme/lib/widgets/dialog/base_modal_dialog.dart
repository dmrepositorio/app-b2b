import 'package:flutter/material.dart';

class BaseModalDialog extends StatelessWidget {
  const BaseModalDialog({
    super.key,
    this.icon,
    this.title,
    this.subtitle,
    this.child,
    this.closeButton = false,
    this.desktopChild,
    this.maxWidth,
    this.svgIcon,
    this.subtitleWidget,
    this.topPadding,
  });

  final IconData? icon;
  final dynamic title;
  final Widget? subtitle;
  final Widget? child;
  final bool closeButton;
  final Widget? desktopChild;
  final double? maxWidth;
  final Widget? svgIcon;
  final Widget? subtitleWidget;
  final dynamic topPadding;

  @override
  Widget build(BuildContext context) {
    final titleWidget = title is Widget
        ? title as Widget
        : (title != null ? Text(title.toString()) : null);
    final top = topPadding is bool
        ? ((topPadding as bool) ? 16.0 : 0.0)
        : (topPadding as double? ?? 0.0);

    return AlertDialog(
      icon: svgIcon ?? (icon != null ? Icon(icon) : null),
      title: titleWidget,
      content: SizedBox(
        width: maxWidth,
        child: Padding(
          padding: EdgeInsets.only(top: top),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (subtitle != null) subtitle!,
              if (subtitleWidget != null) subtitleWidget!,
              if (child != null) child!,
            ],
          ),
        ),
      ),
      actions: closeButton
          ? [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Fechar'),
              ),
            ]
          : null,
    );
  }
}
