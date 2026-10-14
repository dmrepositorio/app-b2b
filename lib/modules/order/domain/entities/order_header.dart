// Package imports:
import 'package:equatable/equatable.dart';

// Project imports:
import 'package:app_jspecas/modules/company/domain/entities/company.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_shipping.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/domain/entities/negotiation.dart';
import 'package:app_jspecas/modules/order/modules/operation/domain/entities/operation.dart';
import 'package:app_jspecas/modules/order/modules/origin/domain/entities/origin.dart';
import 'package:app_jspecas/modules/order/modules/output_type/domain/entities/output_type.dart';
import 'package:app_jspecas/modules/result_center/domain/entities/result_center.dart';

// ignore: must_be_immutable
class OrderHeader extends Equatable {
  final num? id;
  final DateTime? negotiationDate;
  final String? status;
  final String? statusDescription;
  final String? invoiceStatus;
  final bool isPendingOrder;
  final num? originId;
  final num? nfeId;
  final bool? nfeAvailable;
  final num? destinyId;
  String? digitalOrigin;
  String? platform;
  String? observation;
  String? internalObservation;
  num? sellerId;
  num? orderNumber;
  OutputType? outputType;
  Customer? customer;
  Negotiation? negotiation;
  Company? stockCompany;
  Company? company;
  Operation? operation;
  ResultCenter? resultCenter;
  Origin? origin;
  OrderShipping? orderShipping;

  bool get isConfirmedBySystem => invoiceStatus == 'L';

  bool get isPendingConfirmation => status == 'C' && invoiceStatus != 'L';

  bool get isInProgress => status == 'N';

  bool get isOrder => (operation?.id ?? 0) >= 1000;

  bool get canUpdateToOrder =>
      isConfirmedBySystem && !isOrder && isPendingOrder;

  bool get hasOrigin => id != originId;

  bool get isPendingPayment => status == 'PP';

  bool get isPaid => status == 'PG';

  bool get isFuturePayment => status == 'FP';

  bool get isPaymentFailed => status == 'NP';

  OrderHeader({
    this.id,
    this.negotiationDate,
    this.status,
    this.statusDescription,
    this.invoiceStatus,
    this.observation,
    this.internalObservation,
    this.orderNumber,
    this.customer,
    this.negotiation,
    this.stockCompany,
    this.company,
    this.operation,
    this.resultCenter,
    this.sellerId,
    this.outputType,
    this.origin,
    this.orderShipping,
    required this.isPendingOrder,
    this.originId,
    this.nfeId,
    this.nfeAvailable,
    this.destinyId,
    this.digitalOrigin,
    this.platform,
  });

  @override
  List<Object?> get props => [
        id,
        customer,
        negotiation,
        negotiationDate,
        status,
        statusDescription,
        invoiceStatus,
        observation,
        stockCompany,
        company,
        operation,
        resultCenter,
        sellerId,
        outputType,
        origin,
        orderShipping,
        isPendingOrder,
        originId,
        destinyId,
        digitalOrigin,
        destinyId,
        digitalOrigin,
        platform
      ];
}
