import 'package:jslabs_theme/widgets/responsive/responsive_builder.dart';
import 'package:flutter/material.dart';

class ChipPromotion extends StatelessWidget {
  final bool oldPromotionChip;

  const ChipPromotion({
    super.key,
    this.oldPromotionChip = false,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      mobileChild: Container(
        height: oldPromotionChip ? null : 30,
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          borderRadius: oldPromotionChip
              ? const BorderRadius.all(Radius.circular(10))
              : const BorderRadius.only(
                  topLeft: Radius.circular(10),
                  topRight: Radius.circular(10),
                ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 4,
          ),
          child: Text(
            'PROMOÇÃO',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context).colorScheme.surface,
                  fontSize: 11,
                ),
          ),
        ),
      ),
      desktopChild: Container(
        height: 30,
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 4,
            ),
            child: Text(
              'PROMOÇÃO',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).colorScheme.surface,
                    fontSize: 16,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}
