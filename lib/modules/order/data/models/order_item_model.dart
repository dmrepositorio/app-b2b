// Project imports:
import 'package:app_jspecas/modules/order/domain/entities/order_item.dart';
import 'package:app_jspecas/modules/product/data/models/product_model.dart';

class OrderItemModel extends OrderItem {
  const OrderItemModel({
    int? sequence,
    required int orderId,
    required int quantity,
    required num price,
    required num totalPrice,
    required num discountPercentage,
    required num discountValue,
    required ProductModel product,
    required num? profitMargin,
    required num pendingQuantity,
  }) : super(
          sequence: sequence,
          orderId: orderId,
          quantity: quantity,
          price: price,
          totalPrice: totalPrice,
          discountPercentage: discountPercentage,
          discountValue: discountValue,
          product: product,
          profitMargin: profitMargin,
          pendingQuantity: pendingQuantity,
        );

  factory OrderItemModel.fromJson({required Map<String, dynamic> json}) {
    return OrderItemModel(
      sequence: json['sequencia'],
      orderId: json['nunota'],
      quantity: json['qtdneg'],
      price: json['vlrunit'],
      totalPrice: json['vlrtot'],
      discountPercentage: json['percdesc'],
      discountValue: json['vlrdesc'],
      product: ProductModel.fromJson(json: json['produto']),
      profitMargin: json['MB'],
      pendingQuantity: num.tryParse(json['qtdpendente'].toString()) ?? 0,
    );
  }

  factory OrderItemModel.fromEntity({required OrderItem entity}) {
    return OrderItemModel(
      sequence: entity.sequence,
      orderId: entity.orderId,
      quantity: entity.quantity,
      price: entity.price,
      totalPrice: entity.totalPrice,
      discountPercentage: entity.discountPercentage,
      discountValue: entity.discountValue,
      product: ProductModel.fromEntity(entity.product),
      profitMargin: entity.profitMargin,
      pendingQuantity: entity.pendingQuantity,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'sequencia': sequence,
      'nunota': orderId,
      'qtdneg': quantity,
      'vlrunit': price,
      'vlrtot': totalPrice,
      'percdesc': discountPercentage,
      'vlrdesc': discountValue,
      'produto': ProductModel.fromEntity(product).toJson(),
      'MB': profitMargin,
      'qtdpendente': pendingQuantity,
    };
  }

  OrderItemModel copyWith({
    int? sequence,
    int? orderId,
    int? quantity,
    num? price,
    num? totalPrice,
    num? discountPercentage,
    num? discountValue,
    ProductModel? product,
    num? profitMargin,
    num? pendingQuantity,
  }) {
    return OrderItemModel(
      sequence: sequence ?? this.sequence,
      orderId: orderId ?? this.orderId,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      totalPrice: totalPrice ?? this.totalPrice,
      discountPercentage: discountPercentage ?? this.discountPercentage,
      discountValue: discountValue ?? this.discountValue,
      product: product ?? ProductModel.fromEntity(this.product),
      profitMargin: profitMargin ?? this.profitMargin,
      pendingQuantity: pendingQuantity ?? this.pendingQuantity,
    );
  }
}
