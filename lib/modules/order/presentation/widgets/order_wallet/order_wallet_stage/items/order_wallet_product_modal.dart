// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';

// Project imports:

import 'package:jslabs_theme/widgets/primitives/base_button.dart';
import 'package:jslabs_theme/widgets/primitives/base_card.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_state.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_card/product_card.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_quantity_selector.dart';
import 'package:jslabs_theme/widgets/bottom_sheet/base_modal_bottom_sheet.dart';

class OrderWalletProductModal extends StatelessWidget {
  const OrderWalletProductModal({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrderWalletCubit>();
    return BlocBuilder<OrderWalletCubit, OrderWalletState>(
        builder: (context, state) {
      final product = cubit.selectedProduct!.keys.first;
      final quantity = cubit.selectedProduct!.values.first;
      return BaseModalBottomSheet(
        child: Column(
          children: [
            ProductCard(
              onTap: () {},
              product: product,
            ),
            const SizedBox(
              height: 20,
            ),
            BaseCard(
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Selecione a quantidade: ',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  ProductQuantitySelector(
                    shouldRemove: true,
                    quantity: quantity,
                    availableQuantity: (product.availableStorage).toInt(),
                    onAdd: cubit.addSelectedProductQuantity,
                    onRemove: () {},
                  ),
                ],
              ),
            ),
            const SizedBox(
              height: 20,
            ),
            Row(
              children: [
                Expanded(
                  child: BaseButton(
                    borderRadius: 16,
                    child: Text(
                      'Salvar',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 16,
                            color: Theme.of(context).colorScheme.onPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    onPressed: () async {
                      // await cubit.updateProducts();
                      // router.pop();
                    },
                  ),
                ),
              ],
            )
          ],
        ),
      );
    });
  }
}
