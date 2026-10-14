// Package imports:
import 'package:equatable/equatable.dart';

// Project imports:
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/clearance/domain/entities/clearance.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_item_result.dart';

abstract class ProductDetailsState extends Equatable {}

class ProductDetailsInitial extends ProductDetailsState {
  @override
  List<Object> get props => [];
}

class ProductDetailsWarning extends ProductDetailsState {
  final String title;
  final String message;

  ProductDetailsWarning({
    required this.title,
    required this.message,
  });

  @override
  List<Object> get props => [title, message];
}

class ProductDetailsError extends ProductDetailsState
    implements BaseStateError {
  @override
  final String title;

  @override
  final String message;

  final bool isException;

  ProductDetailsError({
    required this.title,
    required this.message,
    this.isException = false,
  });

  @override
  List<Object> get props => [title, message, isException];
}

class ProductDetailsLoading extends ProductDetailsState {
  final bool isLoadingStorage;
  final bool isLoadingHistory;
  final bool reload;

  ProductDetailsLoading({
    this.isLoadingStorage = false,
    this.isLoadingHistory = false,
    this.reload = false,
  });
  @override
  List<Object> get props => [isLoadingStorage, isLoadingHistory];
}

class ProductDetailsChanged extends ProductDetailsState {
  final int imageCarouselIndex;
  final int quantity;
  final num totalPrice;
  final List<Clearance> clearances;
  final OrderItemResult? orderItemResult;

  ProductDetailsChanged({
    required this.imageCarouselIndex,
    required this.quantity,
    required this.totalPrice,
    this.clearances = const [],
    this.orderItemResult,
  });

  @override
  List<Object?> get props => [
        imageCarouselIndex,
        quantity,
        totalPrice,
        clearances,
        orderItemResult,
      ];
}
