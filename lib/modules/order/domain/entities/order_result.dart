// Package imports:
import 'package:app_jspecas/modules/company/domain/entities/company.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/domain/entities/negotiation.dart';
import 'package:equatable/equatable.dart';

class OrderResult extends Equatable {
  final int id;
  final Company? company;
  final String? warning;
  final Negotiation? negotiation;
  final num? operationTypeId;

  const OrderResult({
    required this.id,
    this.company,
    this.warning,
    this.negotiation,
    this.operationTypeId,
  });

  @override
  List<Object?> get props =>
      [id, company, warning, negotiation, operationTypeId];
}
