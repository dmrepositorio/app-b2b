// Dart imports:
import 'dart:developer';

// Flutter imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:currency_text_input_formatter/currency_text_input_formatter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

// Project imports:

import 'package:jslabs_theme/widgets/dialog/base_modal_dialog.dart';
import 'package:jslabs_theme/widgets/primitives/base_button.dart';
import 'package:jslabs_theme/widgets/primitives/base_card.dart';
import 'package:jslabs_theme/widgets/primitives/base_overlay.dart';
import 'package:jslabs_theme/widgets/primitives/base_text_form_field.dart';
import 'package:jslabs_theme/widgets/responsive/responsive_flexible.dart';
import 'package:app_jspecas/core/routes/app_router.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/core/utils/formatters.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/clearance/domain/entities/clearance.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_state.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_wallet/order_wallet_stage/items/order_wallet_remove_item_dialog.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/product_details/product_details_cubit.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/product_details/product_details_states.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_card/product_card.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_price_info.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_quantity_selector.dart';
import 'package:jslabs_theme/widgets/bottom_sheet/base_modal_bottom_sheet.dart';

class ProductDetailsAddItemModal extends StatefulWidget {
  final ProductDetailsCubit cubit;
  final int? sequence;
  final double? profitMargin;
  final Function(ProductDetailsError)? onException;
  final Function(ProductDetailsError)? onError;
  final Function(List<Clearance>)? onClearances;
  final Function(bool)? onItemRemove;
  final bool shouldRemove;
  final int? initialQuantity;

  const ProductDetailsAddItemModal({
    super.key,
    required this.cubit,
    this.profitMargin,
    this.sequence,
    this.onException,
    this.onError,
    this.onClearances,
    this.onItemRemove,
    this.shouldRemove = false,
    this.initialQuantity,
  });

  @override
  State<ProductDetailsAddItemModal> createState() =>
      _ProductDetailsAddItemModalState();

  static Future<void> show(
    BuildContext context, {
    int? sequence,
    double? profitMargin,
    Function(ProductDetailsError exception)? onException,
    Function(ProductDetailsError error)? onError,
    Function(List<Clearance> clearances)? onClearances,
    Function(bool)? onItemRemove,
    bool shouldRemove = false,
    int? initialQuantity,
  }) async {
    final cubit = context.read<ProductDetailsCubit>();

    if (MaterialTheme.getScreenSize(context) != ScreenSize.compact) {
      await showDialog(
        context: context,
        builder: (context) {
          return ProductDetailsAddItemModal(
            cubit: cubit,
            profitMargin: profitMargin,
            sequence: sequence,
            onException: onException,
            onClearances: onClearances,
            onError: onError,
            onItemRemove: onItemRemove,
            shouldRemove: shouldRemove,
            initialQuantity: initialQuantity,
          );
        },
      );
      return;
    }

    return await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        return ProductDetailsAddItemModal(
          cubit: cubit,
          profitMargin: profitMargin,
          sequence: sequence,
          onException: onException,
          onClearances: onClearances,
          onError: onError,
          onItemRemove: onItemRemove,
          shouldRemove: shouldRemove,
          initialQuantity: initialQuantity,
        );
      },
    );
  }
}

class _ProductDetailsAddItemModalState
    extends State<ProductDetailsAddItemModal> {
  ProductDetailsCubit get cubit => widget.cubit;
  late final OrderWalletCubit orderWalletCubit;
  late final CurrencyTextInputFormatter formatter;
  late final CurrencyTextInputFormatter changePriceFormatter;

  @override
  void initState() {
    super.initState();

    orderWalletCubit = context.read<OrderWalletCubit>();

    formatter = CurrencyTextInputFormatter(
      locale: 'pt_BR',
      symbol: 'R\$',
      turnOffGrouping: false,
      // maxValue: cubit.candidateProduct.price!.negotiationPrice!,
      decimalDigits: 2,
    );

    changePriceFormatter = CurrencyTextInputFormatter(
      locale: 'pt_BR',
      symbol: 'R\$',
      turnOffGrouping: false,
      decimalDigits: 2,
    );

    cubit.setQuantity(
        quantity: widget.initialQuantity != null && widget.initialQuantity! > 0
            ? widget.initialQuantity!
            : 1);
  }

  @override
  Widget build(BuildContext context) {
    if (MaterialTheme.getScreenSize(context) == ScreenSize.compact) {
      return BaseModalBottomSheet(
        icon: widget.sequence != null
            ? Icons.shopping_cart_outlined
            : Icons.add_shopping_cart_rounded,
        title: widget.sequence != null ? 'Editar Item' : 'Adicionar Item',
        subtitle: orderWalletCubit.activeOrder != null
            ? 'Pedido: ${orderWalletCubit.activeOrder!.id}'
            : 'Nenhum pedido ativo',
        child: _form(context),
      );
    }

    return BaseModalDialog(
      icon: widget.sequence != null
          ? Icons.shopping_cart_outlined
          : Icons.add_shopping_cart_rounded,
      title: widget.sequence != null ? 'Editar Item' : 'Adicionar Item',
      subtitle: Text(
        orderWalletCubit.activeOrder != null
            ? 'Pedido: ${orderWalletCubit.activeOrder!.id}'
            : 'Nenhum pedido ativo',
        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
            ),
      ),
      child: _form(context),
    );
  }

  Widget _form(BuildContext context) {
    final router = GoRouter.of(context);
    return Column(
      children: [
        BlocBuilder<ProductDetailsCubit, ProductDetailsState>(
            bloc: cubit,
            builder: (context, state) {
              return BaseOverlay(
                dropdownWidth: 260,
                showOverlay:
                    !((getIt<MenuCubit>().user?.profile?.isB2B) ?? false),
                overlayChild: BaseModalBottomSheet(
                  title: 'Alterar Preço',
                  child: Column(
                    children: [
                      BaseTextFormField(
                        labelText: cubit.candidateProduct.price != null &&
                                cubit.candidateProduct.price!
                                        .negotiationPrice !=
                                    cubit.product?.price?.negotiationPrice
                            ? 'Preço original: ${formatter.format(cubit.product!.price!.negotiationPrice!.toStringAsFixed(2))}'
                            : 'Preço',
                        hintText: 'R\$ 0,00',
                        // controller: cubit.candidateProductPriceController,
                        initialValue: changePriceFormatter.format(
                            (cubit.candidateProduct.price?.negotiationPrice ??
                                    0.0)
                                .toStringAsFixed(2)),
                        onChanged: (value) {
                          cubit.setCandidatePrice(
                              price: double.tryParse(
                                    changePriceFormatter
                                        .getUnformattedValue()
                                        .toString(),
                                  ) ??
                                  0);
                        },
                        keyboardType: TextInputType.number,
                        decoration: BaseTextFormFieldDecorationType.outlined,
                        inputFormatters: [changePriceFormatter],
                      ),
                      const Gap(16),
                      BaseButton(
                        borderRadius: 16,
                        child: Text(
                          'Alterar',
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontSize: 16,
                                  ),
                        ),
                        onPressed: () {
                          cubit.changeCandidateProductPrice();
                        },
                      ),
                    ],
                  ),
                ),
                child: ProductCard(
                  product: cubit.candidateProduct,
                  hasCustomPrice: cubit.candidateProduct.price != null &&
                      cubit.candidateProduct.price!.negotiationPrice !=
                          cubit.product!.price!.negotiationPrice!,
                  showQuantity: false,
                  size: ProductCardSize.small,
                  onTap: () {},
                  onInfoTap: widget.profitMargin != null ||
                          Helpers.getCurrentUrlPath(context) ==
                              AppRoutes.orderWallet.path
                      ? () async {
                          router.pop();
                          router.pushRouteReplacement(
                            AppRoutes.productDetails,
                            pathParameters: {
                              'id': cubit.product!.id.toString(),
                            },
                          );
                        }
                      : null,
                  onPriceChange: ((getIt<MenuCubit>().user?.profile?.isB2B) ??
                          false)
                      ? null
                      : () async {
                          if (MaterialTheme.getScreenSize(context) !=
                              ScreenSize.compact) {
                            return;
                          }

                          await showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            showDragHandle: true,
                            builder: (context) {
                              return BaseModalBottomSheet(
                                icon: Icons.monetization_on_outlined,
                                title: 'Alterar Preço',
                                child: Column(
                                  children: [
                                    BaseTextFormField(
                                      labelText: cubit.candidateProduct.price !=
                                                  null &&
                                              cubit.candidateProduct.price!
                                                      .negotiationPrice !=
                                                  cubit.product!.price!
                                                      .negotiationPrice
                                          ? 'Preço original: ${formatter.format(cubit.product!.price!.negotiationPrice!.toStringAsFixed(2))}'
                                          : 'Preço',
                                      hintText: 'R\$ 0,00',
                                      // controller: cubit.candidateProductPriceController,
                                      initialValue: changePriceFormatter.format(
                                          (cubit.candidateProduct.price
                                                      ?.negotiationPrice ??
                                                  0.0)
                                              .toStringAsFixed(2)),
                                      onChanged: (value) {
                                        cubit.setCandidatePrice(
                                            price: double.tryParse(
                                                  changePriceFormatter
                                                      .getUnformattedValue()
                                                      .toString(),
                                                ) ??
                                                0);
                                      },
                                      keyboardType: TextInputType.number,
                                      decoration:
                                          BaseTextFormFieldDecorationType
                                              .outlined,
                                      inputFormatters: [changePriceFormatter],
                                    ),
                                    const Gap(16),
                                    BaseButton(
                                      borderRadius: 16,
                                      child: Text(
                                        'Alterar',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              fontSize: 16,
                                            ),
                                      ),
                                      onPressed: () {
                                        cubit.changeCandidateProductPrice();
                                        Navigator.of(context).pop();
                                      },
                                    ),
                                  ],
                                ),
                              );
                            },
                          );
                        },
                ),
              );
            }),
        const Gap(16),
        Flex(
          crossAxisAlignment: CrossAxisAlignment.start,
          direction: MaterialTheme.getScreenSize(context) == ScreenSize.compact
              ? Axis.vertical
              : Axis.horizontal,
          children: [
            ResponsiveFlexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Quantidade',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                  ),
                  const Gap(8),
                  BaseCard(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Selecione a quantidade: ',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                            BlocBuilder<ProductDetailsCubit,
                                ProductDetailsState>(
                              bloc: cubit,
                              builder: (context, state) {
                                int quantity = 1;

                                if (state is ProductDetailsInitial) {
                                  quantity = 1;
                                } else if (state is ProductDetailsChanged) {
                                  quantity = state.quantity;
                                  // log('Quantity: $quantity Available: ${product.storage!.quantity}');
                                } else {
                                  quantity = cubit.quantity;
                                }

                                log('Quantity: $quantity');

                                return ProductQuantitySelector(
                                  shouldRemove: widget.shouldRemove,
                                  quantity: quantity,
                                  isTextEditable: true,
                                  onQuantityChange: (newQuantity) {
                                    if (newQuantity > 0 &&
                                        newQuantity <=
                                            cubit.candidateProduct
                                                .availableStorage
                                                .toInt()) {
                                      cubit.setQuantity(quantity: newQuantity);
                                    }
                                  },
                                  availableQuantity: !cubit
                                          .candidateProduct.hasStorage
                                      ? (cubit.orderItem?.quantity ?? 0)
                                      : cubit.candidateProduct.availableStorage
                                          .toInt(),
                                  onAdd: cubit.addQuantity,
                                  onRemove: quantity == 1
                                      ? () async {
                                          if (widget.onItemRemove != null) {
                                            bool removeProduct = false;
                                            await showDialog(
                                              context: context,
                                              useRootNavigator: true,
                                              builder: (context) {
                                                return OrderWalletRemoveItemDialog(
                                                  state: OrderWalletWarning(
                                                    title: 'Remover item',
                                                    message:
                                                        'Deseja realmente remover o item do orçamento?',
                                                  ),
                                                  onConfirm: () {
                                                    removeProduct = true;
                                                  },
                                                );
                                              },
                                            );

                                            if (removeProduct) {
                                              widget
                                                  .onItemRemove!(removeProduct);
                                              if (!context.mounted) return;
                                              Navigator.of(context).pop();
                                            }
                                          }
                                        }
                                      : () {
                                          cubit.removeQuantity();
                                        },
                                );
                              },
                            ),
                          ],
                        ),
                        if (!cubit.candidateProduct.hasStorage)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.warning_amber_rounded,
                                color: Colors.red,
                              ),
                              const Gap(8),
                              Text(
                                'Produto sem estoque',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: Colors.red,
                                      fontStyle: FontStyle.italic,
                                    ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (!((getIt<MenuCubit>().user?.profile?.isB2B) ?? false)) ...[
              const Gap(16),
              ResponsiveFlexible(
                child: BlocBuilder<ProductDetailsCubit, ProductDetailsState>(
                    bloc: cubit,
                    builder: (context, state) {
                      return Form(
                        key: cubit.formKey,
                        child: BaseTextFormField(
                          textHeight: 2.6,
                          labelText: cubit.discountType == DiscountType.value
                              ? 'Desconto em R\$'
                              : 'Desconto em %',
                          hintText: cubit.discountType == DiscountType.value
                              ? 'R\$ 0,00'
                              : '0%',
                          decoration: BaseTextFormFieldDecorationType.outlined,
                          keyboardType: TextInputType.number,
                          controller: cubit.discountController,
                          onChanged: (inputValue) {
                            cubit.formKey.currentState!.validate();
                            double value = 0.0;
                            if (cubit.discountType == DiscountType.value) {
                              value =
                                  formatter.getUnformattedValue().toDouble();
                            } else {
                              if (inputValue.isEmpty) {
                                value = 0;
                              } else {
                                value = double.parse(
                                    inputValue.replaceAll(',', '.'));
                              }
                            }

                            if (cubit.discountType == DiscountType.value &&
                                value <=
                                    ((cubit.candidateProduct.price!
                                                .negotiationPrice ??
                                            0.0) *
                                        cubit.quantity)) {
                              cubit.setDiscount(value: value);
                            }

                            if (cubit.discountType == DiscountType.percentage &&
                                value <= 100) {
                              cubit.setDiscountPercentage(value: value);
                            }
                          },
                          onFieldSubmitted: (value) {
                            cubit.formKey.currentState!.validate();
                            if (value.isEmpty) {
                              cubit.setDiscount(value: 0);
                            } else if (Helpers.isNumeric(value)) {
                              if (cubit.discountType == DiscountType.value &&
                                  double.parse(value) <=
                                      (cubit.candidateProduct.price
                                              ?.negotiationPrice ??
                                          0.0)) {
                                cubit.setDiscount(
                                    value: formatter
                                            .getUnformattedValue()
                                            .toDouble() *
                                        cubit.quantity);
                              } else if (cubit.discountType ==
                                      DiscountType.percentage &&
                                  double.parse(value) <= 100) {
                                cubit.setDiscountPercentage(
                                    value: double.parse(value));
                              }
                            }
                          },
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return null;
                            }

                            final doubleValue = double.parse(value
                                .replaceAll(',', '.')
                                .replaceAll('R', '')
                                .replaceAll('\$', ''));

                            if (cubit.discountType == DiscountType.value &&
                                doubleValue >
                                    ((cubit.candidateProduct.price
                                                ?.negotiationPrice ??
                                            0.0) *
                                        cubit.quantity)) {
                              cubit.setDiscount(value: 0);
                              return 'Desconto não pode ser maior que o preço do produto';
                            }

                            if (cubit.discountType == DiscountType.percentage &&
                                doubleValue > 99.0) {
                              cubit.setDiscountPercentage(value: 0);
                              return 'Desconto inválido';
                            }

                            if (cubit.discountType == DiscountType.percentage &&
                                    doubleValue > 100 ||
                                doubleValue == 0.0 ||
                                cubit.totalCandidatePrice -
                                        (cubit.totalCandidatePrice *
                                            (cubit.discountPercentage / 100)) ==
                                    0.0) {
                              cubit.setDiscountPercentage(value: 100);
                              return 'Desconto não pode ser maior que 100%';
                            }

                            return null;
                          },
                          inputFormatters: [
                            if (cubit.candidateProduct.price != null &&
                                cubit.discountType == DiscountType.value) ...[
                              RangeTextInputFormatter(
                                capValue: ((cubit.candidateProduct.price
                                                ?.negotiationPrice ??
                                            0.0) *
                                        cubit.quantity)
                                    .toDouble(),
                              ),
                              formatter,
                            ] else ...[
                              FilteringTextInputFormatter.allow(
                                RegExp(r'^\d+([.,]\d{0,2})?$'),
                              ),
                              RangeTextInputFormatter.percentage(),
                            ]
                          ],
                          suffixWidget: DropdownButton<DiscountType>(
                            value: cubit.discountType,
                            underline: const SizedBox.shrink(),
                            onChanged: (value) {
                              cubit.changeDiscountType(type: value!);
                            },
                            items: const [
                              DropdownMenuItem(
                                value: DiscountType.value,
                                child: Text('R\$'),
                              ),
                              DropdownMenuItem(
                                value: DiscountType.percentage,
                                child: Text('%'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
              ),
            ],
          ],
        ),
        const Gap(16),
        BlocBuilder<ProductDetailsCubit, ProductDetailsState>(
            bloc: cubit,
            builder: (context, state) {
              return Row(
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
                          price: cubit.discountType == DiscountType.value
                              ? cubit.totalCandidatePrice - cubit.discountValue
                              : cubit.totalCandidatePrice -
                                  (cubit.totalCandidatePrice *
                                      (cubit.discountPercentage / 100)),
                        ),
                        if (widget.profitMargin != null) ...[
                          const SizedBox(
                            height: 4,
                          ),
                          Row(
                            children: [
                              Text(
                                'Margem:',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(
                                width: 4,
                              ),
                              Text(
                                '${widget.profitMargin?.toStringAsFixed(2).replaceAll('.', ',') ?? '0'}%',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface,
                                        fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  Expanded(
                    child: BaseButton(
                      borderRadius: 16,
                      onPressed: state is ProductDetailsLoading &&
                              state.isLoadingHistory == false &&
                              state.isLoadingStorage == false
                          ? () {}
                          : () async {
                              if (((getIt<MenuCubit>().user?.profile?.isB2B) ??
                                      false) ||
                                  cubit.formKey.currentState!.validate()) {
                                await cubit.addOrderItem(
                                  orderId: orderWalletCubit.activeOrder!.id,
                                  sequence: widget.sequence,
                                  onException: widget.onException,
                                  onClearances: widget.onClearances,
                                  onError: widget.onError,
                                );
                                if (!context.mounted) return;
                                Navigator.of(context).pop();
                              }
                            },
                      child: state is ProductDetailsLoading &&
                              state.isLoadingHistory == false &&
                              state.isLoadingStorage == false
                          ? CircularProgressIndicator(
                              color: Theme.of(context).colorScheme.surface,
                            )
                          : Text(
                              widget.sequence != null ? 'Editar' : 'Adicionar',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color:
                                        Theme.of(context).colorScheme.onPrimary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                            ),
                    ),
                  )
                ],
              );
            }),
      ],
    );
  }
}
