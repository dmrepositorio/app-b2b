// Flutter imports:
// ignore_for_file: must_be_immutable

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_wallet/order_wallet_stage/items/order_wallet_items_table/editable_item_textfield.dart';

// Package imports:

class ProductQuantitySelectorV2 extends StatefulWidget {
  int availableQuantity;
  int initialQuantity;
  final Function(int value) onAdd;
  final Function(int value) onRemove;
  final Function(int value)? onQuantityChange;
  final bool shouldRemove;
  final bool isTextEditable;
  final bool enabled;
  final bool isReadOnly;

  ProductQuantitySelectorV2({
    super.key,
    this.initialQuantity = 0,
    this.shouldRemove = false,
    this.isTextEditable = false,
    this.onQuantityChange,
    required this.availableQuantity,
    required this.onAdd,
    required this.onRemove,
    this.enabled = true,
    this.isReadOnly = false,
  });

  @override
  State<ProductQuantitySelectorV2> createState() =>
      _ProductQuantitySelectorV2State();
}

class _ProductQuantitySelectorV2State extends State<ProductQuantitySelectorV2> {
  late int quantity;

  @override
  void initState() {
    quantity = widget.initialQuantity;
    super.initState();
  }

  void _changeQuantity(int value) {
    setState(() {
      quantity = value;
    });
    if (widget.onQuantityChange != null) {
      widget.onQuantityChange!(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final iconSize = MaterialTheme.getScreenSize(context) != ScreenSize.compact
        ? 18.0
        : 24.0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!widget.isReadOnly) ...[
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: !widget.enabled || (!widget.shouldRemove && quantity == 0)
                  ? null
                  : () {
                      widget.onRemove(quantity);
                      _changeQuantity(quantity - 1);
                    },
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: widget.shouldRemove
                    ? Icon(
                        size: iconSize,
                        quantity != 1
                            ? Icons.remove_circle_outline_rounded
                            : Icons.delete_outline_outlined,
                        color: Theme.of(context).colorScheme.primary,
                        key: ValueKey(quantity != 1 ? 'minus' : 'delete'),
                      )
                    : Icon(
                        size: iconSize,
                        Icons.remove_circle_outline_rounded,
                        color: widget.enabled && quantity > 0
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.outline,
                        key:
                            ValueKey(quantity != 1 ? 'minus' : 'minusDisabled'),
                      ),
              ),
            ),
          ),
          const SizedBox(
            width: 8,
          ),
        ],
        Tooltip(
          message: !widget.isReadOnly && widget.enabled
              ? 'Estoque disponível: ${widget.availableQuantity}'
              : '',
          child: widget.isTextEditable
              ? SizedBox(
                  width: 40,
                  child: EditableItemTextField(
                    initialValue: quantity.toString(),
                    showEditIcon: false,
                    isMonetary: false,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          height: 2.1,
                        ),
                    decoration: EditableItemTextFieldDecoration.filled,
                    capValue: widget.availableQuantity.toString(),
                    allowEmpty: true,
                    enabled: widget.enabled,
                    isReadOnly: widget.isReadOnly,
                    onSubmitted: (value) {
                      if (widget.onQuantityChange == null) return;

                      final numValue = int.tryParse(value);
                      if (numValue != null && numValue > 0) {
                        widget.onQuantityChange!(numValue);
                      } else {
                        widget.onQuantityChange!(quantity);
                      }

                      _changeQuantity(numValue ?? quantity);
                    },
                    onTapOutside: (value) {
                      if (widget.onQuantityChange == null) return;

                      final numValue = int.tryParse(value);
                      if (numValue != null && numValue > 0) {
                        widget.onQuantityChange!(numValue);
                      } else {
                        widget.onQuantityChange!(quantity);
                      }

                      _changeQuantity(numValue ?? quantity);
                    },
                  ),
                )
              : Container(
                  width: 40,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.outline,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    switchInCurve: Curves.linear,
                    switchOutCurve: Curves.linear,
                    transitionBuilder: (child, animation) {
                      return ScaleTransition(
                        scale: animation,
                        child: child,
                      );
                    },
                    child: SelectableText(
                      widget.availableQuantity == 0 ? '0' : quantity.toString(),
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: !widget.enabled
                              ? Theme.of(context).disabledColor
                              : null),
                      key: ValueKey(quantity),
                    ),
                  ),
                ),
        ),
        if (!widget.isReadOnly) ...[
          const SizedBox(
            width: 8,
          ),
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: !widget.enabled ||
                      (quantity >= widget.availableQuantity) ||
                      (quantity == 999)
                  ? null
                  : () {
                      widget.onAdd(quantity);
                      _changeQuantity(quantity + 1);
                    },
              child: Icon(
                size: iconSize,
                Icons.add_circle_outline_rounded,
                color: widget.enabled && (quantity < widget.availableQuantity)
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.outline,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
