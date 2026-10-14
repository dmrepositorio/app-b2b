import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:brasil_fields/brasil_fields.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:jslabs_theme/widgets/primitives/base_card.dart';

enum TypeShipping {
  pickupStore,
  delivery;
}

class CardShipping extends StatelessWidget {
  final String titlePayment;
  final double shippingValue;
  final bool isSelected;
  final String label;
  final Function onTap;

  const CardShipping({
    super.key,
    required this.titlePayment,
    required this.shippingValue,
    required this.isSelected,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isB2b = (getIt<MenuCubit>().user?.profile?.isB2B ?? false);

    return SizedBox(
      height: 120,
      width: isB2b ? null : 280,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () => onTap.call(),
          child: BaseCard(
            borderColor: isSelected
                ? theme.colorScheme.primary
                : theme.colorScheme.surfaceContainerHighest,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.local_shipping_outlined,
                            color: theme.colorScheme.secondary,
                          ),
                          const Gap(8),
                          Flexible(
                            child: Text(
                              titlePayment,
                              style: theme.textTheme.titleMedium,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.check_circle_outline_rounded,
                      color: isSelected
                          ? theme.colorScheme.primary
                          : theme.colorScheme.surfaceContainerHighest,
                    ),
                  ],
                ),
                const Expanded(
                  child: SizedBox.shrink(),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    //Prazo médio desativado (solicitação)
                    // Text(
                    //   label,
                    //   style: theme.textTheme.titleMedium?.copyWith(
                    //     color: theme.colorScheme.secondary,
                    //     fontWeight: FontWeight.bold,
                    //   ),
                    // ),
                    (shippingValue > 0.0)
                        ? Text(
                            UtilBrasilFields.obterReal(shippingValue),
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        : Text(
                            'Grátis',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: MaterialTheme.lime500.value,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CardTypeShipping extends StatelessWidget {
  final String titlePayment;
  final bool isSelected;
  final Function onTap;
  final TypeShipping typeShipping;

  const CardTypeShipping({
    super.key,
    required this.titlePayment,
    required this.isSelected,
    required this.onTap,
    required this.typeShipping,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      height: 60,
      width: MaterialTheme.isCompactScreen(context) ? null : 280,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () => onTap.call(),
          child: BaseCard(
            borderColor: isSelected
                ? theme.colorScheme.primary
                : theme.colorScheme.surfaceContainerHighest,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Icon(
                            typeShipping == TypeShipping.pickupStore
                                ? Icons.store_mall_directory_rounded
                                : Icons.local_shipping_outlined,
                            color: theme.colorScheme.secondary,
                          ),
                          const Gap(8),
                          Flexible(
                            child: Text(
                              titlePayment,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: theme.colorScheme.secondary,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.check_circle_outline_rounded,
                      color: isSelected
                          ? theme.colorScheme.primary
                          : theme.colorScheme.surfaceContainerHighest,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
