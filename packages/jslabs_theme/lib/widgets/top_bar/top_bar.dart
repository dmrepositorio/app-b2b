import 'package:flutter/material.dart';

class TopBar extends StatelessWidget implements PreferredSizeWidget {
  const TopBar({
    super.key,
    this.title,
    this.centerTitle = false,
    this.onBack,
    this.actions,
    this.automaticallyHide = true,
    this.autoSize = false,
  });

  final String? title;
  final bool centerTitle;
  final VoidCallback? onBack;
  final List<Widget>? actions;
  final bool automaticallyHide;
  final bool autoSize;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: automaticallyHide,
      title: title != null ? Text(title!) : null,
      centerTitle: centerTitle,
      leading: onBack != null
          ? IconButton(icon: const Icon(Icons.arrow_back), onPressed: onBack)
          : null,
      actions: actions,
    );
  }
}
