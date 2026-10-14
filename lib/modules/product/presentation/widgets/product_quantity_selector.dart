// Flutter imports:
// ignore_for_file: must_be_immutable

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_wallet/order_wallet_stage/items/order_wallet_items_table/editable_item_textfield.dart';

// Package imports:

class ProductQuantitySelector extends StatelessWidget {
  int quantity;
  int availableQuantity;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final Function(int value)? onQuantityChange;
  final bool shouldRemove;
  final bool isTextEditable;
  final bool enabled;
  final bool isReadOnly;

  ProductQuantitySelector({
    super.key,
    this.quantity = 1,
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
  Widget build(BuildContext context) {
    final iconSize = MaterialTheme.getScreenSize(context) != ScreenSize.compact
        ? 18.0
        : 24.0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!isReadOnly) ...[
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: !enabled || (!shouldRemove && quantity == 1)
                  ? null
                  : onRemove,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: shouldRemove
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
                        color: quantity != 1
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
          message: !isReadOnly && enabled
              ? 'Estoque disponível: $availableQuantity'
              : '',
          child: isTextEditable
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
                    capValue: availableQuantity.toString(),
                    allowEmpty: true,
                    enabled: enabled,
                    isReadOnly: isReadOnly,
                    onSubmitted: (value) {
                      if (onQuantityChange == null) return;

                      final numValue = int.tryParse(value);
                      if (numValue != null && numValue > 0) {
                        onQuantityChange!(numValue);
                      } else {
                        onQuantityChange!(quantity);
                      }
                    },
                    onTapOutside: (value) {
                      if (onQuantityChange == null) return;

                      final numValue = int.tryParse(value);
                      if (numValue != null && numValue > 0) {
                        onQuantityChange!(numValue);
                      } else {
                        onQuantityChange!(quantity);
                      }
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
                      availableQuantity == 0 ? '0' : quantity.toString(),
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: !enabled
                              ? Theme.of(context).disabledColor
                              : null),
                      key: ValueKey(quantity),
                    ),
                  ),
                ),
        ),
        if (!isReadOnly) ...[
          const SizedBox(
            width: 8,
          ),
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: !enabled ? null : onAdd,
              child: Icon(
                size: iconSize,
                Icons.add_circle_outline_rounded,
                color: quantity < availableQuantity && enabled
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
