// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/base_button.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/product_details/product_details_cubit.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/product_details/product_details_states.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_details/product_details_add_item_modal.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_price_info.dart';
import 'package:jslabs_theme/widgets/bottom_sheet/base_bottom_sheet.dart';

class ProductDetailsBottomSheet extends StatelessWidget {
  const ProductDetailsBottomSheet({
    super.key,
  });
  @override
  Widget build(BuildContext context) {
    // final cubit = context.read<ProductDetailsCubit>();
    // final orderWalletCubit = context.read<OrderWalletCubit>();

    return BlocBuilder<ProductDetailsCubit, ProductDetailsState>(
      builder: (context, state) {
        num? totalPrice;
        if (state is ProductDetailsChanged) {
          totalPrice = state.totalPrice;
        }

        return BaseBottomSheet(
          showDragHandle: false,
          shadow: true,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(
                      height: 4,
                    ),
                    ProductPriceInfo(
                      price: totalPrice,
                    )
                  ],
                ),
              ),
              Expanded(
                child: BaseButton(
                  borderRadius: 16,
                  child: Text('Adicionar',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 16,
                          )),
                  onPressed: () async {
                    if (state is ProductDetailsChanged) {
                      // final totalProducts = List.generate(
                      //     state.quantity, (index) => cubit.product);

                      // orderWalletCubit.addProducts(products: totalProducts);

                      // if (orderWalletCubit.hasProducts) {
                      //   context.showFlash<bool>(
                      //     duration: const Duration(seconds: 10),
                      //     builder: (context, controller) {
                      //       return CustomBar(
                      //         title: 'Produto adicionado ao carrinho',
                      //         message: 'Produto: ${cubit.product.name} ',
                      //         icon: Icons.check_rounded,
                      //         type: CustomBarType.success,
                      //         controller: controller,
                      //       );
                      //     },
                      //   );
                      // }

                      await ProductDetailsAddItemModal.show(context);
                    }
                  },
                ),
              )
            ],
          ),
        );
      },
    );
  }
}
