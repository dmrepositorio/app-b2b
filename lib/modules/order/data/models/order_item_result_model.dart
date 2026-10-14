// Project imports:
import 'package:app_jspecas/modules/order/domain/entities/order_item_result.dart';

class OrderItemResultModel extends OrderItemResult {
  const OrderItemResultModel({
    required int orderId,
    required int sequence,
  }) : super(
          orderId: orderId,
          sequence: sequence,
        );

  factory OrderItemResultModel.fromJson({required Map<String, dynamic> json}) {
    return OrderItemResultModel(
      orderId: json['nunota'],
      sequence: json['sequencia'],
    );
  }

  factory OrderItemResultModel.fromEntity(
      {required OrderItemResult orderItemResult}) {
    return OrderItemResultModel(
      orderId: orderItemResult.orderId,
      sequence: orderItemResult.sequence,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nunota': orderId,
      'sequencia': sequence,
    };
  }
}
