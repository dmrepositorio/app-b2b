// Package imports:

// Package imports:
import 'package:equatable/equatable.dart';

// Project imports:
import 'package:app_jspecas/modules/order/domain/entities/order_header.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_item.dart';

// ignore: must_be_immutable
class Order extends Equatable {
  final OrderHeader orderHeader;
  final List<OrderItem> items;
  final num? profitMargin;
  final num? icmsBase;
  final num? icmsValue;
  final num? stValue;
  num totalPrice;

  num get subtotal => items.fold<num>(
      0, (previousValue, element) => previousValue + (element.totalPrice));

  num get totalDiscount => items.fold<num>(
      0, (previousValue, element) => previousValue + (element.discountValue));

  Order(
      {required this.orderHeader,
      this.items = const [],
      this.totalPrice = 0,
      this.profitMargin,
      this.icmsBase,
      this.icmsValue,
      this.stValue});

  @override
  List<Object?> get props => [
        orderHeader,
        totalPrice,
        items,
        profitMargin,
        icmsBase,
        icmsValue,
        stValue
      ];
}
