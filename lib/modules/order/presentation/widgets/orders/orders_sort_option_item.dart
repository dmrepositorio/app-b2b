import 'package:flutter/material.dart';

class OrderSortOptionItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isReversed;
  final bool isSelected;
  final Color? color;

  const OrderSortOptionItem({
    Key? key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.isReversed = false,
    this.isSelected = false,
    this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: <Widget>[
          CircleAvatar(
            radius: 36,
            backgroundColor: !isSelected
                ? color ?? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.surface,
            child: CircleAvatar(
              radius: 34,
              backgroundColor: isSelected
                  ? color ?? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.surface,
              foregroundColor: isSelected
                  ? Theme.of(context).colorScheme.surface
                  : color ?? Theme.of(context).colorScheme.primary,
              child: Transform.rotate(
                angle: isReversed ? 3.14159 : 0,
                child: Icon(icon),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}
