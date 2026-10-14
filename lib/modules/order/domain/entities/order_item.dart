// Package imports:
import 'package:equatable/equatable.dart';

// Project imports:
import 'package:app_jspecas/modules/product/domain/entities/product.dart';

class OrderItem extends Equatable {
  final int? sequence;
  final int orderId;
  final int quantity;
  final num price;
  final num totalPrice;
  final num discountPercentage;
  final num discountValue;
  final num? profitMargin;
  final Product product;
  final num pendingQuantity;

  const OrderItem({
    this.sequence,
    required this.orderId,
    required this.quantity,
    required this.product,
    this.price = 0.0,
    this.totalPrice = 0.0,
    this.discountPercentage = 0.0,
    this.discountValue = 0.0,
    this.profitMargin,
    this.pendingQuantity = 0,
  });

  double get totalDiscount => (totalPrice - discountValue).toDouble();
  double get totalProductPrice =>
      ((price * quantity) - discountValue).toDouble();

  @override
  List<Object?> get props => [
        sequence,
        orderId,
        quantity,
        price,
        totalPrice,
        discountPercentage,
        discountValue,
        product,
        profitMargin,
        pendingQuantity,
      ];
}
