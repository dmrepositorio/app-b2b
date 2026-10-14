import 'package:app_jspecas/modules/company/domain/entities/company.dart';
import 'package:app_jspecas/modules/order/modules/operation/domain/entities/operation.dart';
import 'package:equatable/equatable.dart';

class OrderListingFilter extends Equatable {
  final DateTime? startDate;
  final DateTime? endDate;
  final String? status;
  final Operation? top;
  final Company? company;

  const OrderListingFilter({
    required this.startDate,
    required this.endDate,
    this.status,
    this.top,
    this.company,
  });

  @override
  List<Object?> get props => [startDate, endDate, status, top, company];
}