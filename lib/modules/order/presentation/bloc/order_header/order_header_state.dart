// Package imports:
import 'package:equatable/equatable.dart';

// Project imports:
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_header.dart';

abstract interface class OrderHeaderState extends Equatable {}

class OrderHeaderInitial extends OrderHeaderState {
  @override
  List<Object?> get props => [];
}

class OrderHeaderLoading extends OrderHeaderState {
  final bool showLoading;

  OrderHeaderLoading({
    this.showLoading = true,
  });

  @override
  List<Object?> get props => [];
}

class OrderHeaderLoaded extends OrderHeaderState {
  final OrderHeader? orderHeader;

  OrderHeaderLoaded({
    this.orderHeader,
  });

  @override
  List<Object?> get props => [orderHeader];
}

class OrderHeaderError extends OrderHeaderState implements BaseStateError {
  @override
  final String title;

  @override
  final String message;

  OrderHeaderError({
    required this.title,
    required this.message,
  });

  @override
  List<Object?> get props => [title, message];
}
