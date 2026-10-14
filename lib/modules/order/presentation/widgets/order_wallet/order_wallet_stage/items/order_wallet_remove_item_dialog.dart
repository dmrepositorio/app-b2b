// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:go_router/go_router.dart';

// Project imports:
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_state.dart';

class OrderWalletRemoveItemDialog extends StatefulWidget {
  final OrderWalletWarning state;

  final Function() onConfirm;

  const OrderWalletRemoveItemDialog({
    super.key,
    required this.state,
    required this.onConfirm,
  });

  @override
  State<OrderWalletRemoveItemDialog> createState() =>
      _OrderWalletRemoveItemDialogState();
}

class _OrderWalletRemoveItemDialogState
    extends State<OrderWalletRemoveItemDialog> {
  @override
  Widget build(BuildContext context) {
    final router = GoRouter.of(context);
    return AlertDialog(
      title: Text(
        widget.state.title,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.state.message,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 16,
                ),
          ),
          const SizedBox(
            height: 16,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () {
                  router.pop();
                },
                child: Text(
                  'Cancelar',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 14,
                      ),
                ),
              ),
              const SizedBox(
                width: 16,
              ),
              TextButton(
                onPressed: () async {
                  widget.onConfirm();
                  router.pop();
                },
                child: Text(
                  'Confirmar',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 14,
                      ),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}
