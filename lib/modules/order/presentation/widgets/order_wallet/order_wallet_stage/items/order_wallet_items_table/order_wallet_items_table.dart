import 'package:flutter/material.dart';

// Package imports:
import 'package:brasil_fields/brasil_fields.dart';
import 'package:collection/collection.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/base_hoverable_text_button.dart';
import 'package:jslabs_theme/widgets/primitives/base_image_display.dart';
import 'package:app_jspecas/core/routes/app_router.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/modules/order/data/models/order_item_model.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_item.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_state.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_wallet/order_wallet_stage/items/order_wallet_items_table/editable_item_textfield.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_details/product_clearances_modal.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_details/product_exception_modal.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_quantity_selector.dart';

class OrderWalletItemsTable extends StatefulWidget {
  final bool isReadOnly;
  final bool b2b;
  final List<OrderItem>? items;

  const OrderWalletItemsTable({
    super.key,
    this.isReadOnly = false,
    this.items,
    this.b2b = false,
  }) : assert(!isReadOnly || items != null);

  @override
  State<OrderWalletItemsTable> createState() => _OrderWalletItemsTableState();
}

class _OrderWalletItemsTableState extends State<OrderWalletItemsTable> {
  late final OrderWalletCubit cubit;

  @override
  void initState() {
    cubit = context.read<OrderWalletCubit>();

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final headerStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
          fontWeight: FontWeight.bold,
        );
    final cellStyle = Theme.of(context).textTheme.bodySmall;
    const double cellPadding = 16;
    return BlocConsumer<OrderWalletCubit, OrderWalletState>(
      listener: (context, state) async {
        if (state is OrderWalletItemWarning) {
          if (state.isException && state.clearances == null) {
            if (!context.mounted) return;
            await ProductExceptionModal.show(
              context: context,
              message: state.message!,
              title: state.title!,
            );
            return;
          }

          if (state.clearances != null) {
            if (!context.mounted) return;
            ProductClearancesModal.show(
              context: context,
              clearances: state.clearances!,
            );
          }
        }
      },
      builder: (context, state) {
        List<OrderItem> items = [];

        if (widget.isReadOnly) {
          items = widget.items!;
        } else {
          items = cubit.order!.items;
        }

        return Container(
          padding: const EdgeInsets.all(16),
          width: double.infinity,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
          child: Table(
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            columnWidths: const {
              0: IntrinsicColumnWidth(),
              1: IntrinsicColumnWidth(),
              2: IntrinsicColumnWidth(),
              3: IntrinsicColumnWidth(),
              4: IntrinsicColumnWidth(),
              5: IntrinsicColumnWidth(),
              6: FixedColumnWidth(150),
              7: IntrinsicColumnWidth(),
            },
            children: [
              TableRow(
                children: [
                  if (MaterialTheme.getScreenSize(context) !=
                      ScreenSize.expanded)
                    TableCell(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: SelectableText(
                          'Imagem',
                          style: headerStyle,
                        ),
                      ),
                    ),
                  TableCell(
                    child: SelectableText(
                      'Produto',
                      style: headerStyle,
                    ),
                  ),
                  TableCell(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: SelectableText(
                        'Preço Unit.',
                        style: headerStyle,
                      ),
                    ),
                  ),
                  TableCell(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: SelectableText(
                        'Desconto (R\$)',
                        style: headerStyle,
                      ),
                    ),
                  ),
                  TableCell(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: SelectableText(
                        'Desconto (%)',
                        style: headerStyle,
                      ),
                    ),
                  ),
                  TableCell(
                    child: SelectableText(
                      'Quantidade',
                      style: headerStyle,
                    ),
                  ),
                  TableCell(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: SelectableText(
                        'Total',
                        style: headerStyle,
                      ),
                    ),
                  ),
                  if ((!widget.isReadOnly) || widget.b2b)
                    const TableCell(
                      child: SizedBox.shrink(),
                    ),
                ],
              ),
              ...items.mapIndexed((index, item) {
                return TableRow(
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: index == items.length - 1
                          ? BorderSide.none
                          : BorderSide(
                              color: Theme.of(context).colorScheme.outline,
                            ),
                    ),
                  ),
                  children: [
                    if (MaterialTheme.getScreenSize(context) !=
                        ScreenSize.expanded)
                      TableCell(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical: cellPadding, horizontal: 8),
                          child: BaseImageDisplay(
                            imageUrl: item.product.images
                                ?.firstWhereOrNull(
                                  (element) => element.url != null,
                                )
                                ?.url,
                            imageIndex: 0,
                            imagePreview: true,
                            imageUrls: item.product.images
                                ?.map((e) => e.url!)
                                .toList(),
                            width: 150,
                            height: 100,
                          ),
                        ),
                      ),
                    TableCell(
                      child: Padding(
                        padding:
                            const EdgeInsets.symmetric(vertical: cellPadding),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            BaseHoverableTextButton(
                              text: item.product.name ?? 'Nome não disponível',
                              style: cellStyle,
                              onPressed: () {
                                GoRouter.of(context).pushRouteReplacement(
                                  AppRoutes.productDetails,
                                  pathParameters: {
                                    'id': item.product.id.toString()
                                  },
                                );
                              },
                            ),
                            // SelectableText(
                            //   item.product.name ?? 'Nome não disponível',
                            //   style: cellStyle,
                            // ),
                            if (item.profitMargin != null) ...[
                              SelectableText.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'Marca: ',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            fontSize: 13,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .secondaryContainer,
                                          ),
                                    ),
                                    TextSpan(
                                      text: (item.product.brand?.description ??
                                              '')
                                          .toUpperCase(),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            fontSize: 12,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurface,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              SelectableText.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'Margem Bruta: ',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            fontSize: 13,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .secondaryContainer,
                                          ),
                                    ),
                                    TextSpan(
                                      text:
                                          '${item.profitMargin.toString().replaceAll('.', ',')}%',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            fontSize: 12,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurface,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    // PREÇO DO ITEM
                    TableCell(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: cellPadding,
                          horizontal: 8,
                        ),
                        child: EditableItemTextField(
                          prefixText: 'R\$ ',
                          initialValue: item.price
                              .toStringAsFixed(2)
                              .replaceAll('.', ','),
                          enabled: (state is! OrderWalletLoading),
                          isReadOnly: widget.isReadOnly,
                          errorText: item.price !=
                                      item.product.price?.negotiationPrice &&
                                  !widget.isReadOnly
                              ? 'Preço alterado'
                              : null,
                          errorTooltip: !widget.isReadOnly
                              ? 'Preço Original: R\$ ${item.product.price?.negotiationPrice?.toStringAsFixed(2).replaceAll('.', ',')}'
                              : null,
                          onTapOutside: (value) {
                            if (value == item.price.toStringAsFixed(2)) {
                              return;
                            }
                            //recalculate the discount value and percentage based on the new price
                            final discountPercentage = item.discountPercentage;
                            final totalPrice =
                                double.parse(value) * item.quantity;
                            final newDiscountValue =
                                totalPrice * discountPercentage / 100;
                            final newDiscountPercentage =
                                newDiscountValue / totalPrice * 100;

                            cubit.updateOrderItem(
                              item: OrderItemModel.fromEntity(entity: item)
                                  .copyWith(
                                price: double.parse(value),
                                totalPrice: totalPrice,
                                discountValue: newDiscountValue,
                                discountPercentage: newDiscountPercentage,
                              ),
                            );
                          },
                          onSubmitted: (value) {
                            if (value == item.price.toStringAsFixed(2)) {
                              return;
                            }
                            final discountPercentage = item.discountPercentage;
                            final totalPrice =
                                double.parse(value) * item.quantity;
                            final newDiscountValue =
                                totalPrice * discountPercentage / 100;
                            final newDiscountPercentage =
                                newDiscountValue / totalPrice * 100;
                            cubit.updateOrderItem(
                              item: OrderItemModel.fromEntity(entity: item)
                                  .copyWith(
                                price: double.parse(value),
                                totalPrice: totalPrice,
                                discountValue: newDiscountValue,
                                discountPercentage: newDiscountPercentage,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    // DESCONTO EM REAIS
                    TableCell(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: cellPadding,
                          horizontal: 8,
                        ),
                        child: EditableItemTextField(
                          prefixText: 'R\$ ',
                          initialValue: item.discountValue
                              .toStringAsFixed(2)
                              .replaceAll('.', ','),
                          // capValue:
                          //     (item.price * item.quantity).toStringAsFixed(2),
                          enabled: (state is! OrderWalletLoading),
                          isReadOnly: widget.isReadOnly,
                          onTapOutside: (value) {
                            final cleanedValue = value.replaceAll(',', '.');
                            if (cleanedValue ==
                                item.discountValue.toStringAsFixed(2)) {
                              return;
                            }
                            cubit.updateOrderItem(
                              item: OrderItemModel.fromEntity(entity: item)
                                  .copyWith(
                                discountValue: double.parse(cleanedValue),
                                discountPercentage: double.parse(cleanedValue) /
                                    ((item.price * item.quantity)) *
                                    100,
                                totalPrice: (item.price * item.quantity),
                              ),
                            );
                          },
                          onSubmitted: (value) {
                            if (value ==
                                item.discountValue.toStringAsFixed(2)) {
                              return;
                            }
                            cubit.updateOrderItem(
                              item: OrderItemModel.fromEntity(entity: item)
                                  .copyWith(
                                discountValue: double.parse(value),
                                discountPercentage: double.parse(value) /
                                    ((item.price * item.quantity)) *
                                    100,
                                totalPrice: (item.price * item.quantity),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    // DESCONTO EM PORCENTAGEM
                    TableCell(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: cellPadding,
                          horizontal: 8,
                        ),
                        child: EditableItemTextField(
                          prefixText: '% ',
                          initialValue: item.discountPercentage
                              .toStringAsFixed(2)
                              .replaceAll('.', ','),
                          isMonetary: true,
                          capValue: '99,99',
                          maxLength: 5,
                          enabled: (state is! OrderWalletLoading),
                          isReadOnly: widget.isReadOnly,
                          onTapOutside: (value) {
                            if (value ==
                                item.discountPercentage.toStringAsFixed(2)) {
                              return;
                            }

                            cubit.updateOrderItem(
                              item: OrderItemModel.fromEntity(entity: item)
                                  .copyWith(
                                discountPercentage: double.parse(value),
                                discountValue: (item.price * item.quantity) *
                                    double.parse(value) /
                                    100,
                                totalPrice: (item.price * item.quantity),
                              ),
                            );
                          },
                          onSubmitted: (value) {
                            if (value ==
                                item.discountPercentage.toStringAsFixed(2)) {
                              return;
                            }
                            cubit.updateOrderItem(
                              item: OrderItemModel.fromEntity(entity: item)
                                  .copyWith(
                                discountPercentage: double.parse(value),
                                discountValue: (item.price * item.quantity) *
                                    double.parse(value) /
                                    100,
                                totalPrice: (item.price * item.quantity),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    TableCell(
                      child: Padding(
                        padding:
                            const EdgeInsets.symmetric(vertical: cellPadding),
                        child: ProductQuantitySelector(
                          quantity: item.quantity,
                          isTextEditable: (!widget.isReadOnly || widget.b2b),
                          availableQuantity: item.product.hasStorage
                              ? item.product.availableStorage.toInt()
                              : item.quantity,
                          shouldRemove: false,
                          enabled: (state is! OrderWalletLoading),
                          isReadOnly: widget.isReadOnly ^ widget.b2b,
                          onAdd: item.quantity < item.product.availableStorage
                              ? () {
                                  //recalculate the discount value and percentage based on the new quantity
                                  final discountPercentage =
                                      item.discountPercentage;
                                  final totalPrice =
                                      item.price * (item.quantity + 1);
                                  final newDiscountValue =
                                      totalPrice * discountPercentage / 100;
                                  final newDiscountPercentage =
                                      newDiscountValue / totalPrice * 100;

                                  cubit.updateOrderItem(
                                    item:
                                        OrderItemModel.fromEntity(entity: item)
                                            .copyWith(
                                      quantity: item.quantity + 1,
                                      totalPrice: totalPrice,
                                      discountValue: newDiscountValue,
                                      discountPercentage: newDiscountPercentage,
                                    ),
                                  );
                                }
                              : () {},
                          onRemove: () {
                            //recalculate the discount value and percentage based on the new quantity
                            final discountPercentage = item.discountPercentage;
                            final totalPrice = item.price * (item.quantity - 1);
                            final newDiscountValue =
                                totalPrice * discountPercentage / 100;
                            final newDiscountPercentage =
                                newDiscountValue / totalPrice * 100;
                            cubit.updateOrderItem(
                              item: OrderItemModel.fromEntity(entity: item)
                                  .copyWith(
                                quantity: item.quantity - 1,
                                totalPrice: totalPrice,
                                discountValue: newDiscountValue,
                                discountPercentage: newDiscountPercentage,
                              ),
                            );
                          },
                          onQuantityChange: (value) {
                            final discountPercentage = item.discountPercentage;
                            final totalPrice = item.price * value;
                            final newDiscountValue =
                                totalPrice * discountPercentage / 100;
                            final newDiscountPercentage =
                                newDiscountValue / totalPrice * 100;
                            cubit.updateOrderItem(
                              item: OrderItemModel.fromEntity(entity: item)
                                  .copyWith(
                                quantity: value,
                                totalPrice: totalPrice,
                                discountValue: newDiscountValue,
                                discountPercentage: newDiscountPercentage,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    TableCell(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: cellPadding, horizontal: 8),
                        child: Text(
                          UtilBrasilFields.obterReal(item.totalDiscount),
                          softWrap: false,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: MaterialTheme.lime500.value,
                                    fontSize: 20,
                                  ),
                        ),
                      ),
                    ),
                    if (!widget.isReadOnly || widget.b2b)
                      TableCell(
                        child: Padding(
                            padding: const EdgeInsets.symmetric(
                                vertical: cellPadding),
                            child: IconButton(
                              iconSize: 18,
                              icon: Icon(
                                Icons.delete_outline_outlined,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              onPressed: () async {
                                if (item.sequence == null) {
                                  return;
                                }
                                bool confirm = false;
                                await showDialog(
                                  context: context,
                                  builder: (context) {
                                    return AlertDialog(
                                      title: const Text('Remover item'),
                                      content: const Text(
                                          'Deseja realmente remover este item?'),
                                      actions: [
                                        TextButton(
                                          onPressed: () {
                                            confirm = true;
                                            Navigator.of(context).pop();
                                          },
                                          child: const Text('Sim'),
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            confirm = false;
                                            Navigator.of(context).pop();
                                          },
                                          child: const Text('Não'),
                                        ),
                                      ],
                                    );
                                  },
                                );

                                if (confirm) {
                                  cubit.removeOrderItem(
                                    sequence: item.sequence!,
                                    removeProduct: true,
                                  );
                                }
                              },
                            )),
                      ),
                  ],
                );
              }).toList(),
            ],
          ),
        );
      },
    );
  }
}
