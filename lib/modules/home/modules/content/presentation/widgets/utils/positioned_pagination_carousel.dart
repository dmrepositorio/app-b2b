import 'package:flutter/material.dart';

enum TypePaginationCarousel {
  left,
  right,
}

class PositionedPaginationCarousel extends StatelessWidget {
  final Function onTap;
  final Function? onLongPress;
  final TypePaginationCarousel typePaginationCarousel;
  final double? topPosition;
  final double buttonSize;

  const PositionedPaginationCarousel({
    super.key,
    required this.onTap,
    this.onLongPress,
    required this.typePaginationCarousel,
    this.topPosition,
    this.buttonSize = 45,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: typePaginationCarousel == TypePaginationCarousel.right ? 20 : null,
      left: typePaginationCarousel == TypePaginationCarousel.left ? 20 : null,
      top: topPosition != null ? topPosition! - buttonSize / 2 : null,
      child: Container(
        height: buttonSize,
        width: buttonSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Theme.of(context).colorScheme.primary,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              spreadRadius: 1,
              blurRadius: 4,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: GestureDetector(
          onLongPress: () => onLongPress?.call(),
          child: IconButton(
            iconSize: buttonSize * 0.5,
            tooltip: typePaginationCarousel == TypePaginationCarousel.right
                ? 'Próximo'
                : 'Anterior',
            icon: typePaginationCarousel == TypePaginationCarousel.right
                ? const Icon(Icons.arrow_forward)
                : const Icon(Icons.arrow_back),
            onPressed: () => onTap.call(),
            color: Theme.of(context).colorScheme.onSecondary,
          ),
        ),
      ),
    );
  }
}
