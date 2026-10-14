import 'package:flutter/material.dart';

class FavoriteButton extends StatelessWidget {
  final bool isFavorite;
  final VoidCallback onPressed;
  final bool filled;

  const FavoriteButton({
    super.key,
    required this.isFavorite,
    required this.onPressed,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    if (!filled) {
      return MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onPressed,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, animation) {
              return ScaleTransition(
                scale: animation,
                child: child,
              );
            },
            child: Icon(
              key: ValueKey<bool>(isFavorite),
              isFavorite ? Icons.favorite : Icons.favorite_outline_outlined,
              color: isFavorite
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
      );
    }
    return IconButton.filled(
      icon: const Icon(Icons.favorite_outline_outlined),
      tooltip: 'Adicionar a lista de desejos',
      isSelected: isFavorite,
      style: ButtonStyle(
        backgroundColor: isFavorite
            ? WidgetStateProperty.all<Color>(
                Theme.of(context).colorScheme.primary,
              )
            : WidgetStateProperty.all<Color>(
                Theme.of(context).colorScheme.surface,
              ),
        iconColor: WidgetStateProperty.all<Color>(
          isFavorite
              ? Theme.of(context).colorScheme.surface
              : Theme.of(context).colorScheme.primary,
        ),
      ),
      onPressed: onPressed,
    );
  }
}
