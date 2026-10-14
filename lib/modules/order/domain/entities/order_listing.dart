// Package imports:
import 'package:app_jspecas/modules/order/modules/negotiation/domain/entities/negotiation.dart';
import 'package:equatable/equatable.dart';

class OrderListing extends Equatable {
  final num id;
  final num customerId;
  final String customerName;
  final String statusconf;
  final num sellerId;
  final Negotiation negotiation;
  final DateTime negotiationDate;
  final DateTime updatedAt;
  final String? status;
  final String? statusDescription;
  final String? invoiceStatus;
  final int? clearancesLength;
  final DateTime? confirmationDate;
  final num? vlrnota;
  final num? operationType;
  final bool isPendingOrder;
  final num? originId;

  const OrderListing({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.statusconf,
    required this.sellerId,
    required this.negotiation,
    required this.negotiationDate,
    required this.updatedAt,
    required this.isPendingOrder,
    required this.originId,
    this.status,
    this.statusDescription,
    this.invoiceStatus,
    this.clearancesLength,
    this.confirmationDate,
    this.vlrnota,
    this.operationType,
  });

  bool get isConfirmedBySystem => invoiceStatus == 'L' && clearancesLength == 0;

  bool get isInProgress => status == 'N';

  bool get isApproved =>
      invoiceStatus == 'A' && (operationType == 1100 || operationType == 1138);

  bool get isOrder => (operationType ?? 0) >= 1000;

  bool get canUpdateToOrder =>
      isConfirmedBySystem && !isOrder && isPendingOrder;

  @override
  List<Object?> get props => [
        id,
        customerId,
        customerName,
        sellerId,
        negotiation,
        negotiationDate,
        updatedAt,
        status,
        statusDescription,
        invoiceStatus,
        clearancesLength,
        vlrnota,
        operationType,
        isPendingOrder,
        originId,
      ];
}
