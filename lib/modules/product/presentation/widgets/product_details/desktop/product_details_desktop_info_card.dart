// Flutter imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/favorite/presentation/bloc/favorite_cubit.dart';
import 'package:app_jspecas/modules/favorite/presentation/bloc/favorite_state.dart';
import 'package:app_jspecas/modules/favorite/presentation/widgets/favorite_button.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_price_info.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:jslabs_theme/widgets/primitives/base_button.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/product_details/product_details_cubit.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/product_details/product_details_states.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_quantity_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Package imports:
import 'package:gap/gap.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/base_card.dart';
import 'package:app_jspecas/modules/company/domain/entities/company.dart';
import 'package:app_jspecas/modules/product/domain/entities/product.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_details/product_details_add_button.dart';

class ProductDetailsDesktopInfoCard extends StatelessWidget {
  final Product product;
  final Company stockCompany;
  final GlobalKey buttonKey;

  const ProductDetailsDesktopInfoCard({
    super.key,
    required this.product,
    required this.stockCompany,
    required this.buttonKey,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = getIt<ProductDetailsCubit>();
    return Stack(
      children: [
        BaseCard(
          key: buttonKey,
          padding: const EdgeInsets.symmetric(
            vertical: 22,
            horizontal: 16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SelectableText(product.name ?? 'Não Disponível',
                  style: Theme.of(context).textTheme.headlineMedium),
              const Gap(8),
              Row(
                children: [
                  Expanded(
                    child: SelectableText(
                      'Código: ${product.id}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: SelectableText(
                      'Part Number: ${product.partNumber ?? 'Não Disponível'}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: SelectableText(
                      'Marca: ${product.brand?.description ?? 'Não Disponível'}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
              const Gap(8),
              Row(
                children: [
                  Expanded(
                    child: SelectableText(
                      'Ref. Fornecedor: ${product.supplierReference ?? 'Não Disponível'}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  Expanded(
                    child: SelectableText(
                      'NCM: ${product.ncm ?? 'Não Disponível'}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  Expanded(
                    child: SelectableText(
                      'Descrição: ${product.complementaryDescription ?? 'Não Disponível'}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
              const Gap(16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: SelectableText(
                  'Estoque da Filial: ${stockCompany.shortName}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 18,
                      ),
                ),
                subtitle: Row(
                  children: [
                    SelectableText.rich(
                      TextSpan(
                        text: 'Disponível: ',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                        children: [
                          TextSpan(
                            text: product.availableStorage.toString(),
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ],
                      ),
                    ),
                    const Gap(12),
                    SelectableText.rich(
                      TextSpan(
                        text: 'Reservado: ',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                        children: [
                          TextSpan(
                            text: product.reservedStorage.toString(),
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (((getIt<MenuCubit>().user?.profile?.isB2B) ?? false) &&
                  product.hasStorage)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: SelectableText(
                    'Quantidade',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 18,
                        ),
                  ),
                  subtitle:
                      BlocBuilder<ProductDetailsCubit, ProductDetailsState>(
                    builder: (context, state) {
                      int quantity = 0;

                      if (state is ProductDetailsInitial) {
                        quantity = 1;
                      } else if (state is ProductDetailsChanged) {
                        quantity = state.quantity;
                      } else {
                        quantity = cubit.quantity;
                      }

                      return ProductQuantitySelector(
                        shouldRemove: false,
                        enabled: true,
                        isReadOnly: false,
                        quantity: quantity,
                        isTextEditable: true,
                        onQuantityChange: (value) {
                          cubit.setQuantity(quantity: value);
                        },
                        availableQuantity: product.availableStorage.toInt(),
                        onAdd: cubit.quantity < product.availableStorage.toInt()
                            ? () => cubit.addQuantity(product: product)
                            : () => {},
                        onRemove: cubit.removeQuantity,
                      );
                    },
                  ),
                ),
              const Gap(12),
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.spaceBetween,
                  runAlignment: WrapAlignment.spaceBetween,
                  children: [
                    if (!(getIt<OrderWalletCubit>().hasValidActiveOrder))
                      BaseButton(
                        expands: false,
                        color: MaterialTheme.lime500.value,
                        filled: true,
                        onPressed: () async {
                          await cubit.addProduct(
                            context,
                            productId: product.id.toString(),
                          );
                        },
                        child: Text('Crie um pedido para ver o preço',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color:
                                      Theme.of(context).colorScheme.onPrimary,
                                )),
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          product.price?.negotiationPrice != null &&
                                  product.price!.negotiationPrice! > 0
                              ? ProductPriceInfo(
                                  price: cubit.product!.price!.negotiationPrice,
                                  productPrice: cubit.product!.price!,
                                  hasPromotion:
                                      cubit.product?.promotion != null,
                                )
                              : SelectableText(
                                  'Preço não disponível',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      )
                                      .copyWith(
                                        color: MaterialTheme.lime500.value,
                                        fontSize: 30,
                                      ),
                                ),
                          const Gap(4),
                          if (cubit.product?.price?.description != null)
                            Text(
                              cubit.product!.price!.description!,
                              // product.price!.description,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color:
                                        Theme.of(context).colorScheme.onSurface,
                                  ),
                            ),
                        ],
                      ),
                    if (product.canAddToCart &&
                        (getIt<OrderWalletCubit>().hasValidActiveOrder) &&
                        (product.price?.negotiationPrice != null &&
                            product.price!.negotiationPrice! > 0))
                      ProductDetailsAddButton(
                        // key: buttonKey,
                        productId: product.id.toString(),
                        isFloatingActionButton: false,
                      ),
                  ],
                ),
              )
            ],
          ),
        ),
        Positioned(
          right: 16,
          top: 16,
          child: BlocBuilder<FavoriteCubit, FavoriteState>(
            builder: (context, state) {
              final favoriteCubit = context.read<FavoriteCubit>();

              return FavoriteButton(
                isFavorite: favoriteCubit.isProductInWishList(
                  productId: product.realId,
                ),
                onPressed: () async {
                  await favoriteCubit.addProductToWishList(product: product);
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
