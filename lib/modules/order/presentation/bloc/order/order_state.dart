// Package imports:
import 'package:equatable/equatable.dart';

// Project imports:
import 'package:app_jspecas/modules/order/domain/entities/active_order.dart';
import 'package:app_jspecas/modules/order/domain/entities/order.dart';

abstract interface class OrderState extends Equatable {}

class OrderInitial extends OrderState {
  @override
  List<Object> get props => [];
}

class OrderLoading extends OrderState {
  final bool showMainLoader;

  OrderLoading({this.showMainLoader = true});
  @override
  List<Object> get props => [showMainLoader];
}

class OrderLoaded extends OrderState {
  final Order? order;
  final ActiveOrder? activeOrder;
  final num? transformedOrderId;

  OrderLoaded({this.order, this.activeOrder, this.transformedOrderId});

  @override
  List<Object?> get props => [order, activeOrder, transformedOrderId];
}

class OrderError extends OrderState {
  final String message;

  OrderError({required this.message});

  @override
  List<Object?> get props => [message];
}
