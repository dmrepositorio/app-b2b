// Flutter imports:
import 'package:app_jspecas/modules/order/presentation/widgets/order_wallet/order_wallet_stage/payment/order_wallet_stage_payment.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';

// Project imports:
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_state.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_wallet/order_wallet_stage/header/order_wallet_stage_header.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_wallet/order_wallet_stage/items/order_wallet_stage_items.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_wallet/order_wallet_stage/result/order_wallet_stage_result.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_wallet/order_wallet_stage/shipping/order_wallet_stage_shipping.dart';

class OrderWalletStageManager extends StatelessWidget {
  const OrderWalletStageManager({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrderWalletCubit>();
    return BlocBuilder<OrderWalletCubit, OrderWalletState>(
      builder: (context, state) {
        return _mapStepToStage(cubit.orderStage);
      },
    );
  }

  Widget _mapStepToStage(OrderWalletStage step) {
    switch (step) {
      case OrderWalletStage.items:
        return const OrderWalletStageItems();
      case OrderWalletStage.shipping:
        return const OrderWalletStageShipping();
      case OrderWalletStage.header:
        return const OrderWalletStageHeader();
      case OrderWalletStage.result:
        return const OrderWalletStageResult();
      case OrderWalletStage.payment:
        return const OrderWalletStagePayment();
      default:
        return const OrderWalletStageItems();
    }
  }
}
