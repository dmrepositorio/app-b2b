// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:app_jspecas/modules/region/domain/entities/region.dart';

// Package imports:

class RegionSelectorItem extends StatelessWidget {
  final Region region;
  final bool isSelected;
  final VoidCallback? onTap;

  const RegionSelectorItem({
    super.key,
    required this.region,
    required this.isSelected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (onTap != null) {
          onTap!();
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.outline,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              region.name ?? 'No name',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            isSelected
                ? Icon(
                    Icons.check_circle_rounded,
                    color: Theme.of(context).colorScheme.primary,
                    size: 20,
                  )
                : Icon(
                    Icons.circle_outlined,
                    color: Theme.of(context).colorScheme.outline,
                    size: 20,
                  )
          ],
        ),
      ),
    );
  }
}
