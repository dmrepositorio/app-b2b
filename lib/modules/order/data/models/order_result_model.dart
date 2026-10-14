// Project imports:
import 'package:app_jspecas/modules/company/data/models/company_model.dart';
import 'package:app_jspecas/modules/company/domain/entities/company.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_result.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/data/models/negotiation_model.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/domain/entities/negotiation.dart';

class OrderResultModel extends OrderResult {
  const OrderResultModel({
    required int id,
    Company? company,
    String? warning,
    Negotiation? negotiation,
    num? operationTypeId,
  }) : super(
          id: id,
          company: company,
          warning: warning,
          negotiation: negotiation,
          operationTypeId: operationTypeId,
        );

  factory OrderResultModel.fromJson({required Map<String, dynamic> json}) {
    return OrderResultModel(
      id: json['nunota'],
      company: json['company'] != null
          ? CompanyModel.fromJson(json: json['company'])
          : null,
      warning: json['status'] == 'success' ? null : json['status'],
      negotiation: json['negociacao'] != null
          ? NegotiationModel.fromJson(json: json['negociacao'])
          : null,
      operationTypeId: num.tryParse(json['codtipoper'].toString()),
    );
  }

  factory OrderResultModel.fromEntity({required OrderResult orderResult}) {
    return OrderResultModel(
      id: orderResult.id,
      company: orderResult.company != null
          ? CompanyModel.fromEntity(company: orderResult.company!)
          : null,
      warning: orderResult.warning,
      negotiation: orderResult.negotiation != null
          ? NegotiationModel.fromEntity(entity: orderResult.negotiation!)
          : null,
      operationTypeId: orderResult.operationTypeId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nunota': id,
      'company': company != null
          ? CompanyModel.fromEntity(company: company!).toJson()
          : null,
      'aviso': warning,
      'codtipvenda': negotiation != null
          ? NegotiationModel.fromEntity(entity: negotiation!).toJson()
          : null,
      'codtipoper': operationTypeId,
    };
  }
}
