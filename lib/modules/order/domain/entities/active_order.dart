// Package imports:
import 'package:app_jspecas/modules/order/modules/negotiation/domain/entities/negotiation.dart';
import 'package:equatable/equatable.dart';

class ActiveOrder extends Equatable {
  final int id;
  final num? customerId;
  final String? corporativeName;
  final Negotiation? negotiation;
  final num? operationTypeId;
  final DateTime date;

  const ActiveOrder({
    required this.id,
    required this.customerId,
    required this.corporativeName,
    this.negotiation,
    this.operationTypeId,
    required this.date,
  });

  ActiveOrder.now({
    required this.id,
    this.customerId,
    this.corporativeName,
    this.negotiation,
    this.operationTypeId,
  }) : date = DateTime.now();

  @override
  List<Object?> get props => [
        id,
        customerId,
        corporativeName,
        negotiation,
        operationTypeId,
        date,
      ];
}
