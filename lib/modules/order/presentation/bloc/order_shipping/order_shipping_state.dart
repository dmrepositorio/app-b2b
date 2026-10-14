// Package imports:
import 'package:app_jspecas/modules/address/domain/entities/address.dart';
import 'package:app_jspecas/modules/order/domain/entities/simulate_order_shipping.dart';
import 'package:equatable/equatable.dart';

// Project imports:
import 'package:app_jspecas/core/errors/failures.dart';

abstract interface class OrderShippingState extends Equatable {}

class OrderShippingInitial extends OrderShippingState {
  @override
  List<Object?> get props => [];
}

class OrderShippingLoading extends OrderShippingState {
  OrderShippingLoading();

  @override
  List<Object?> get props => [];
}

class OrderShippingLoaded extends OrderShippingState {
  final List<SimulateOrderShipping> listSimulatedShipping;
  final SimulateOrderShipping? selectedSimulatedShipping;
  final Address? stockCompanyAddress;

  OrderShippingLoaded({
    required this.listSimulatedShipping,
    this.selectedSimulatedShipping,
    this.stockCompanyAddress,
  });

  @override
  List<Object?> get props => [
        listSimulatedShipping,
      ];
}

class OrderShippingError extends OrderShippingState implements BaseStateError {
  @override
  final String title;

  @override
  final String message;

  OrderShippingError({
    required this.title,
    required this.message,
  });

  @override
  List<Object?> get props => [title, message];
}
