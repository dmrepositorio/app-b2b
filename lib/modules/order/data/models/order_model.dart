// Project imports:
// ignore_for_file: must_be_immutable

// Project imports:
import 'package:app_jspecas/modules/order/data/models/order_header_model.dart';
import 'package:app_jspecas/modules/order/data/models/order_item_model.dart';
import 'package:app_jspecas/modules/order/domain/entities/order.dart';

class OrderModel extends Order {
  OrderModel(
      {required OrderHeaderModel orderHeader,
      required List<OrderItemModel> items,
      required num totalPrice,
      num? profitMargin,
      num? icmsBase,
      num? icmsValue,
      num? stValue})
      : super(
            orderHeader: orderHeader,
            items: items,
            totalPrice: totalPrice,
            profitMargin: profitMargin,
            icmsBase: icmsBase,
            icmsValue: icmsValue,
            stValue: stValue);

  factory OrderModel.fromJson({required Map<String, dynamic> json}) {
    return OrderModel(
      orderHeader: OrderHeaderModel.fromJson(json: json['cabecalho']),
      items: json['itens'] != null
          ? (json['itens'] as List)
              .map(
                (item) => OrderItemModel.fromJson(json: item),
              )
              .toList()
          : [],
      totalPrice: json['preco_total'],
      profitMargin: num.tryParse(json['MB'].toString()),
      icmsBase: num.tryParse(json['BASEICMS'].toString()),
      icmsValue: num.tryParse(json['VLRICMS'].toString()),
      stValue: num.tryParse(json['VLRSUBST'].toString()),
    );
  }

  factory OrderModel.fromEntity({required Order order}) {
    return OrderModel(
        orderHeader: OrderHeaderModel.fromEntity(
          entity: order.orderHeader,
        ),
        items: order.items
            .map(
              (item) => OrderItemModel.fromEntity(entity: item),
            )
            .toList(),
        totalPrice: order.totalPrice,
        profitMargin: order.profitMargin,
        icmsBase: order.icmsBase,
        icmsValue: order.icmsValue,
        stValue: order.stValue);
  }

  Map<String, dynamic> toJson() {
    return {
      'cabecalho': OrderHeaderModel.fromEntity(entity: orderHeader).toJson(),
      'itens': items
          .map(
            (item) => OrderItemModel.fromEntity(entity: item).toJson(),
          )
          .toList(),
      'preco_total': totalPrice,
      'MB': profitMargin,
      'BASEICMS': icmsBase,
      'VLRICMS': icmsValue,
      'VLRSUBST': stValue
    };
  }

  OrderModel copyWith({
    OrderHeaderModel? orderHeader,
    List<OrderItemModel>? items,
    num? totalPrice,
    num? profitMargin,
    num? icmsBase,
    num? icmsValue,
    num? stValue,
  }) {
    return OrderModel(
      orderHeader:
          orderHeader ?? OrderHeaderModel.fromEntity(entity: this.orderHeader),
      items: items ??
          this
              .items
              .map((item) => OrderItemModel.fromEntity(entity: item))
              .toList(),
      totalPrice: totalPrice ?? this.totalPrice,
      profitMargin: profitMargin ?? this.profitMargin,
      icmsBase: icmsBase ?? this.icmsBase,
      icmsValue: icmsValue ?? this.icmsValue,
      stValue: stValue ?? this.stValue,
    );
  }
}
