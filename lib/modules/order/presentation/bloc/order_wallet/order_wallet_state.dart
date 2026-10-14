// Flutter imports:

import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:equatable/equatable.dart';

// Project imports:
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/clearance/domain/entities/clearance.dart';
import 'package:app_jspecas/modules/order/domain/entities/order.dart';
import 'package:app_jspecas/modules/product/domain/entities/product.dart';

enum OrderWalletStage {
  header,
  items,
  shipping,
  payment,
  result;
}

class OrderWalletStageData {
  final OrderWalletStage stage;
  final int index;

  const OrderWalletStageData(this.stage, this.index);

  @override
  String toString() => '${stage.name}: $index';
}

extension FilteredStageExtension on OrderWalletStage {
  int get filteredIndex {
    if ((getIt<MenuCubit>().user?.profile?.isB2B ?? false)) {
      final filteredList = getIt<OrderWalletCubit>().stagesFiltered;

      return filteredList.firstWhere((s) => s.stage == this).index;
    } else {
      return index;
    }
  }
}

extension OrderWalletStageExtension on OrderWalletStage {
  IconData get icon {
    switch (this) {
      case OrderWalletStage.header:
        return Icons.person_outline_outlined;
      case OrderWalletStage.items:
        return Icons.shopping_cart_outlined;
      case OrderWalletStage.shipping:
        return Icons.local_shipping_outlined;
      case OrderWalletStage.payment:
        return Icons.wallet_outlined;
      case OrderWalletStage.result:
        return Icons.check_circle_outline;
    }
  }

  String get title {
    switch (this) {
      case OrderWalletStage.header:
        return 'Dados';
      case OrderWalletStage.items:
        return 'Itens';
      case OrderWalletStage.shipping:
        return 'Transporte';
      case OrderWalletStage.payment:
        return 'Pagamento';
      case OrderWalletStage.result:
        return 'Resumo';
    }
  }
}

abstract class OrderWalletState extends Equatable {}

class OrderWalletInitial extends OrderWalletState {
  @override
  List<Object?> get props => [];
}

// ignore: must_be_immutable
class OrderWalletLoading extends OrderWalletState {
  final OrderWalletStage oldStage;
  bool showLoading;
  bool isRefreshing = false;

  OrderWalletLoading({
    required this.oldStage,
    this.showLoading = true,
    this.isRefreshing = false,
  });

  @override
  List<Object?> get props => [];
}

class OrderWalletLoaded extends OrderWalletState {
  final Order order;
  final OrderWalletStage orderStage;
  final Map<Product, int>? selectedProduct;

  OrderWalletLoaded({
    required this.orderStage,
    required this.order,
    this.selectedProduct,
  });

  @override
  List<Object?> get props => [];

  @override
  toString() =>
      'OrderWalletLoaded(items: ${order.items.length}, price: ${order.totalPrice}, orderStage: $orderStage, selectedProduct: ${selectedProduct?.keys.first.name}, selectedNegotiation: ${order.orderHeader.negotiation})';
}

class OrderWalletConfirmed extends OrderWalletState {
  final OrderWalletStage orderStage;
  final String? warning;

  OrderWalletConfirmed({
    required this.orderStage,
    this.warning,
  });

  @override
  List<Object?> get props => [
        orderStage,
        warning,
      ];

  @override
  toString() =>
      'OrderWalletConfirmed(orderStage: $orderStage, warning: $warning)';
}

class OrderWalletError extends OrderWalletState implements BaseStateError {
  @override
  final String title;

  @override
  final String message;

  final OrderWalletStage oldStage;

  OrderWalletError({
    required this.title,
    required this.message,
    required this.oldStage,
  });

  @override
  List<Object?> get props => [
        title,
        message,
      ];
}

class OrderWalletWarning extends OrderWalletState implements BaseStateError {
  @override
  final String title;

  @override
  final String message;

  final int? orderItemSequence;

  OrderWalletWarning({
    required this.title,
    required this.message,
    this.orderItemSequence,
  });

  @override
  List<Object?> get props => [
        title,
        message,
        orderItemSequence,
      ];
}

class OrderWalletItemWarning extends OrderWalletState {
  final String? title;
  final String? message;
  final bool isException;
  final List<Clearance>? clearances;

  OrderWalletItemWarning({
    this.title,
    this.message,
    this.clearances,
    this.isException = false,
  });

  @override
  List<Object?> get props => [
        title,
        message,
        clearances,
        isException,
      ];
}
