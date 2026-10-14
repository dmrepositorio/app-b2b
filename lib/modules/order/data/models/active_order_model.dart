// Project imports:
import 'package:app_jspecas/modules/order/domain/entities/active_order.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/data/models/negotiation_model.dart';

class ActiveOrderModel extends ActiveOrder {
  const ActiveOrderModel({
    required super.id,
    required super.customerId,
    required super.corporativeName,
    required super.negotiation,
    required super.operationTypeId,
    required super.date,
  });

  factory ActiveOrderModel.fromJson({required Map<String, dynamic> json}) {
    return ActiveOrderModel(
      id: json['id'],
      customerId: num.tryParse(json['customerId'].toString()),
      corporativeName: json['corporativeName'],
      negotiation: json['negotiation'] != null
          ? NegotiationModel.fromJson(json: json['negotiation'])
          : null,
      date: DateTime.parse(json['date']),
      operationTypeId: num.tryParse(json['codtipoper'].toString()),
    );
  }

  factory ActiveOrderModel.fromEntity({required ActiveOrder activeOrder}) {
    return ActiveOrderModel(
      id: activeOrder.id,
      customerId: activeOrder.customerId,
      corporativeName: activeOrder.corporativeName,
      negotiation: activeOrder.negotiation != null
          ? NegotiationModel.fromEntity(entity: activeOrder.negotiation!)
          : null,
      date: activeOrder.date,
      operationTypeId: activeOrder.operationTypeId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customerId': customerId,
      'corporativeName': corporativeName,
      'negotiation': negotiation != null
          ? NegotiationModel.fromEntity(entity: negotiation!).toJson()
          : null,
      'codtipoper': operationTypeId,
      'date': date.toIso8601String(),
    };
  }
}
