// Project imports:
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_listing.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/data/models/negotiation_model.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/domain/entities/negotiation.dart';

class OrderListingModel extends OrderListing {
  const OrderListingModel({
    required num id,
    required num customerId,
    required String customerName,
    required String statusconf,
    required num sellerId,
    required Negotiation negotiation,
    required DateTime negotiationDate,
    required DateTime updatedAt,
    required bool isPendingOrder,
    String? status,
    String? statusDescription,
    String? invoiceStatus,
    int? clearancesLength,
    DateTime? confirmationDate,
    num? vlrnota,
    num? operationType,
    num? originId,
  }) : super(
          id: id,
          customerId: customerId,
          customerName: customerName,
          statusconf: statusconf,
          negotiation: negotiation,
          sellerId: sellerId,
          negotiationDate: negotiationDate,
          updatedAt: updatedAt,
          status: status,
          statusDescription: statusDescription,
          invoiceStatus: invoiceStatus,
          clearancesLength: clearancesLength,
          confirmationDate: confirmationDate,
          vlrnota: vlrnota,
          operationType: operationType,
          isPendingOrder: isPendingOrder,
          originId: originId,
        );

  factory OrderListingModel.fromJson({required Map<String, dynamic> json}) {
    final isPendingOrder = json['pendente'] == 'S';

    return OrderListingModel(
      id: num.parse(json['nunota'].toString()),
      customerId: num.parse(json['codparc'].toString()),
      customerName: json['nomeparc'],
      statusconf: json['statusconf'],
      negotiation: NegotiationModel.fromJson(json: json['negociacao']),
      sellerId: num.parse(json['codvend'].toString()),
      negotiationDate: Helpers.stringToDateTime(json['dtneg'], withTime: true),
      updatedAt: Helpers.stringToDateTime(json['dtalter'], withTime: true),
      status: json['statusapp_valor'],
      statusDescription: json['statusapp_detalhe'],
      invoiceStatus: json['statusnota'],
      clearancesLength: int.tryParse(json['liberacao'].toString()) ?? 0,
      confirmationDate: json['ad_dhconfirmacao'] != null
          ? Helpers.stringToDateTime(json['ad_dhconfirmacao'], withTime: true)
          : null,
      vlrnota: num.tryParse(json['vlrnota'].toString()),
      operationType: num.tryParse(json['codtipoper'].toString()),
      isPendingOrder: isPendingOrder,
      originId: num.tryParse(json['nunota_origem'].toString()),
    );
  }

  factory OrderListingModel.fromEntity({required OrderListing entity}) {
    return OrderListingModel(
      id: entity.id,
      customerId: entity.customerId,
      customerName: entity.customerName,
      statusconf: entity.statusconf,
      negotiation: entity.negotiation,
      sellerId: entity.sellerId,
      negotiationDate: entity.negotiationDate,
      updatedAt: entity.updatedAt,
      status: entity.status,
      statusDescription: entity.statusDescription,
      invoiceStatus: entity.invoiceStatus,
      clearancesLength: entity.clearancesLength,
      confirmationDate: entity.confirmationDate,
      vlrnota: entity.vlrnota,
      operationType: entity.operationType,
      isPendingOrder: entity.isPendingOrder,
      originId: entity.originId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nunota': id,
      'codparc': customerId,
      'nomeparc': customerName,
      'negociacao': NegotiationModel.fromEntity(entity: negotiation).toJson(),
      'codvend': sellerId,
      'statusconf': statusconf,
      'dtneg': Helpers.dateTimeToString(negotiationDate),
      'dtalter': Helpers.dateTimeToString(updatedAt, withTime: true),
      'statusapp_valor': status,
      'statusapp_detalhe': statusDescription,
      'statusnota': invoiceStatus,
      'liberacao': clearancesLength,
      'ad_dhconfirmacao': confirmationDate != null
          ? Helpers.dateTimeToString(confirmationDate!, withTime: true)
          : null,
      'vlrnota': vlrnota,
      'codtipoper': operationType,
      'pendente': isPendingOrder ? 'S' : 'N',
      'nunota_origem': originId,
    };
  }
}
