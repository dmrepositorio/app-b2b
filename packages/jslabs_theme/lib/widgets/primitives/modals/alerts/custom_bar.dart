import 'package:flash/flash.dart';
import 'package:flutter/material.dart';

enum CustomBarType { success, error, warning, info }

class CustomBar extends StatelessWidget {
  const CustomBar({
    super.key,
    this.title,
    required this.message,
    this.icon,
    required this.controller,
    this.type,
    this.showDetails = false,
    this.trailing,
    this.onTap,
  });

  final String? title;
  final String message;
  final IconData? icon;
  final FlashController<Object?> controller;
  final CustomBarType? type;
  final bool showDetails;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final onColor = Theme.of(context).colorScheme.onInverseSurface;
    return Material(
      elevation: 4,
      borderRadius: BorderRadius.circular(12),
      color: Theme.of(context).colorScheme.inverseSurface,
      child: ListTile(
        onTap: onTap,
        iconColor: onColor,
        textColor: onColor,
        leading: icon != null ? Icon(icon, color: onColor) : null,
        title: title != null ? Text(title!, style: TextStyle(color: onColor)) : null,
        subtitle: Text(message, style: TextStyle(color: onColor)),
        trailing: trailing ??
            IconButton(
              icon: Icon(Icons.close, color: onColor),
              onPressed: controller.dismiss,
            ),
      ),
    );
  }
}
