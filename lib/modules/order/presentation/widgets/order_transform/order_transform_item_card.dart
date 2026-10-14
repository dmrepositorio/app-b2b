import 'package:jslabs_theme/widgets/primitives/base_card.dart';
import 'package:jslabs_theme/widgets/primitives/base_image_display.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/modules/order/data/models/order_item_model.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_item.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_transform/order_transform_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';

// ignore: must_be_immutable
class OrderTransformItemCard extends StatefulWidget {
  final OrderItem orderItem;
  Function(OrderItem item, bool isQuantityChange)? onSelected;

  OrderTransformItemCard({
    super.key,
    required this.orderItem,
    this.onSelected,
  });

  @override
  State<OrderTransformItemCard> createState() => _OrderTransformItemCardState();
}

class _OrderTransformItemCardState extends State<OrderTransformItemCard> {
  OrderItem get orderItem => widget.orderItem;

  bool isSelected = false;

  late int _quantity;
  late final TextEditingController _controller;

  void _toggleSelected() {
    setState(() {
      isSelected = !isSelected;
      if (widget.onSelected != null) {
        widget.onSelected!(
          (OrderItemModel.fromEntity(entity: orderItem).copyWith(
            quantity: _quantity,
          )),
          false,
        );
      }
    });
  }

  void _updateQuantity(int quantity) {
    setState(() {
      _quantity = quantity;
    });
  }

  @override
  void initState() {
    _quantity = orderItem.pendingQuantity.toInt();
    _controller =
        TextEditingController(text: orderItem.pendingQuantity.toString());

    _controller.addListener(() {
      if (_controller.text.isEmpty) {
        _controller.text = '1';
        _updateQuantity(1);
        if (isSelected) {
          widget.onSelected?.call(
            (OrderItemModel.fromEntity(
              entity: orderItem,
            ).copyWith(
              quantity: _quantity,
            )),
            true,
          );
        }
      }
      if (int.tryParse(_controller.text) != null) {
        if (int.parse(_controller.text) < 1) {
          _controller.text = '1';
        }
        _updateQuantity(int.parse(_controller.text));
        if (isSelected) {
          widget.onSelected?.call(
            (OrderItemModel.fromEntity(
              entity: orderItem,
            ).copyWith(
              quantity: _quantity,
            )),
            true,
          );
        }
      }
      if (int.tryParse(_controller.text) != null) {
        if (int.parse(_controller.text) > orderItem.pendingQuantity) {
          _controller.text = orderItem.pendingQuantity.toString();
        }
        _updateQuantity(int.parse(_controller.text));
        if (isSelected) {
          widget.onSelected?.call(
            (OrderItemModel.fromEntity(
              entity: orderItem,
            ).copyWith(
              quantity: _quantity,
            )),
            true,
          );
        }
      }
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final iconSize = MaterialTheme.getScreenSize(context) != ScreenSize.compact
        ? 18.0
        : 24.0;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: _toggleSelected,
        child: Stack(
          children: [
            BaseCard(
              borderColor: isSelected
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.outline,
              borderWidth: isSelected ? 2 : 1,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BaseImageDisplay(
                        imageUrl: orderItem.product.images?.firstOrNull?.url,
                        imageIndex: 0,
                        imageUrls: orderItem.product.images
                            ?.map((e) => e.url!)
                            .toList(),
                        height: 100,
                        width: 100,
                      ),
                      const Gap(16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              orderItem.product.name.toString(),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                            if (orderItem.product.filialStorage != null &&
                                orderItem
                                    .product.filialStorage!.isNotEmpty) ...[
                              const Gap(4),
                              SelectableText.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'Qtde. do Orçamento: ',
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
                                      text: orderItem.quantity.toString(),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            fontSize: 13,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurface,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            const Gap(4),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    MouseRegion(
                                      cursor: SystemMouseCursors.click,
                                      child: GestureDetector(
                                        onTap: () {
                                          if (_quantity > 1) {
                                            _updateQuantity(_quantity - 1);
                                            _controller.text =
                                                _quantity.toString();
                                            if (isSelected) {
                                              widget.onSelected?.call(
                                                (OrderItemModel.fromEntity(
                                                  entity: orderItem,
                                                ).copyWith(
                                                  quantity: _quantity,
                                                )),
                                                true,
                                              );
                                            }
                                          }
                                        },
                                        child: AnimatedSwitcher(
                                          duration:
                                              const Duration(milliseconds: 300),
                                          child: Icon(
                                            size: iconSize,
                                            Icons.remove_circle_outline_rounded,
                                            color: _quantity != 1
                                                ? Theme.of(context)
                                                    .colorScheme
                                                    .primary
                                                : Theme.of(context)
                                                    .colorScheme
                                                    .outline,
                                            key: ValueKey(_quantity != 1
                                                ? 'minus'
                                                : 'minusDisabled'),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(
                                      width: 8,
                                    ),
                                    SizedBox(
                                      width: 40,
                                      child: TextField(
                                        controller: _controller,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium,
                                        enabled: orderItem.pendingQuantity > 1,
                                        onChanged: (value) {
                                          if (value.isEmpty) {
                                            _controller.text = '1';
                                            _updateQuantity(1);
                                            if (isSelected) {
                                              widget.onSelected?.call(
                                                (OrderItemModel.fromEntity(
                                                  entity: orderItem,
                                                ).copyWith(
                                                  quantity: _quantity,
                                                )),
                                                true,
                                              );
                                            }
                                          }

                                          if (int.tryParse(value) != null) {
                                            if (int.parse(value) < 1) {
                                              _controller.text = '1';
                                            }
                                            _updateQuantity(int.parse(value));
                                            if (isSelected) {
                                              widget.onSelected?.call(
                                                (OrderItemModel.fromEntity(
                                                  entity: orderItem,
                                                ).copyWith(
                                                  quantity: _quantity,
                                                )),
                                                true,
                                              );
                                            }
                                          }
                                        },
                                        textAlign: TextAlign.center,
                                        inputFormatters: [
                                          FilteringTextInputFormatter
                                              .digitsOnly,
                                        ],
                                        keyboardType: TextInputType.number,
                                        textAlignVertical:
                                            TextAlignVertical.center,
                                        decoration: InputDecoration(
                                          border: OutlineInputBorder(
                                            borderSide: BorderSide.none,
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderSide: BorderSide(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .primary,
                                              width: 2,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          isDense: true,
                                          contentPadding: EdgeInsets.zero,
                                          fillColor: Theme.of(context)
                                              .colorScheme
                                              .outline,
                                          filled: true,
                                          suffixIconConstraints:
                                              const BoxConstraints(
                                            minWidth: 16,
                                            minHeight: 16,
                                          ),
                                          errorStyle: TextStyle(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .primary,
                                            fontSize: 12,
                                          ),
                                          errorBorder: InputBorder.none,
                                          focusedErrorBorder: InputBorder.none,
                                          suffixIconColor: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(
                                      width: 8,
                                    ),
                                    MouseRegion(
                                      cursor: SystemMouseCursors.click,
                                      child: GestureDetector(
                                        onTap: () {
                                          if (_quantity <
                                              orderItem.pendingQuantity) {
                                            _updateQuantity(_quantity + 1);
                                            _controller.text =
                                                _quantity.toString();
                                            if (isSelected) {
                                              widget.onSelected?.call(
                                                (OrderItemModel.fromEntity(
                                                  entity: orderItem,
                                                ).copyWith(
                                                    quantity: _quantity)),
                                                true,
                                              );
                                            }
                                          }
                                        },
                                        child: Icon(
                                          size: iconSize,
                                          Icons.add_circle_outline_rounded,
                                          color: _quantity <
                                                  orderItem.pendingQuantity
                                              ? Theme.of(context)
                                                  .colorScheme
                                                  .primary
                                              : Theme.of(context)
                                                  .colorScheme
                                                  .outline,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                // ProductQuantitySelector(
                                //   availableQuantity:
                                //       orderItem.pendingQuantity.toInt(),
                                //   quantity: _quantity,
                                //   onAdd: () {
                                //     if (_quantity < orderItem.pendingQuantity) {
                                //       _updateQuantity(_quantity + 1);
                                //       if (isSelected) {
                                //         widget.onSelected?.call(
                                //           (OrderItemModel.fromEntity(
                                //             entity: orderItem,
                                //           ).copyWith(quantity: _quantity)),
                                //         );
                                //       }
                                //     }
                                //   },
                                //   onRemove: () {
                                //     _updateQuantity(_quantity - 1);
                                //     if (isSelected) {
                                //       widget.onSelected?.call(
                                //         (OrderItemModel.fromEntity(
                                //           entity: orderItem,
                                //         ).copyWith(
                                //           quantity: _quantity,
                                //         )),
                                //       );
                                //     }
                                //   },
                                //   isTextEditable: true,
                                //   enabled: true,
                                //   isReadOnly: false,
                                //   onQuantityChange: (value) {
                                //     log('value: $value');
                                //     _updateQuantity(value);
                                //     // if (isSelected) {
                                //     //   widget.onSelected?.call(
                                //     //     (OrderItemModel.fromEntity(
                                //     //       entity: orderItem,
                                //     //     ).copyWith(
                                //     //       quantity: _quantity,
                                //     //     )),
                                //     //   );
                                //     // }
                                //   },
                                // ),
                                const Spacer(),
                                LabeledText(
                                  label: 'Total',
                                  text: (orderItem.discountPercentage != 0 ||
                                          orderItem.discountValue != 0)
                                      ? '${(orderItem.price * _quantity)}'
                                      : '${(orderItem.price - orderItem.discountValue) * _quantity}',
                                  isPrice: true,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: MaterialTheme.lime500.value,
                                        fontSize: 20,
                                      ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: Visibility(
                visible: isSelected,
                child: Icon(
                  Icons.check_circle_rounded,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
