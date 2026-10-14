// Project imports:
import 'package:app_jspecas/modules/company/data/models/company_model.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_info.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/data/models/negotiation_model.dart';
import 'package:app_jspecas/modules/order/modules/operation/data/models/operation_model.dart';
import 'package:app_jspecas/modules/order/modules/output_type/data/models/output_type_model.dart';
import 'package:app_jspecas/modules/shipping/data/models/shipping_option_model.dart';
import 'package:app_jspecas/modules/shipping/data/models/shipping_type_model.dart';

class OrderInfoModel extends OrderInfo {
  const OrderInfoModel({
    required List<ShippingOptionModel> shippingOptions,
    required List<ShippingTypeModel> shippingTypes,
    required List<OutputTypeModel> outputTypes,
    required List<CompanyModel> companies,
    required List<OperationModel> operations,
    required List<NegotiationModel> negotiations,
  }) : super(
          shippingOptions: shippingOptions,
          shippingTypes: shippingTypes,
          outputTypes: outputTypes,
          companies: companies,
          operations: operations,
          negotiations: negotiations,
        );

  factory OrderInfoModel.fromJson({required Map<String, dynamic> json}) {
    return OrderInfoModel(
      shippingOptions: (json['shippingOptions'] as List)
          .map((e) => ShippingOptionModel.fromJson(json: e))
          .toList(),
      shippingTypes: (json['shippingTypes'] as List)
          .map((e) => ShippingTypeModel.fromJson(json: e))
          .toList(),
      outputTypes: (json['outputTypes'] as List)
          .map((e) => OutputTypeModel.fromJson(json: e))
          .toList(),
      companies: (json['companies'] as List)
          .map((e) => CompanyModel.fromJson(json: e))
          .toList(),
      operations: (json['operations'] as List)
          .map((e) => OperationModel.fromJson(json: e))
          .toList(),
      negotiations: (json['negotiations'] as List)
          .map((e) => NegotiationModel.fromJson(json: e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'shippingOptions': shippingOptions
          .map((e) => ShippingOptionModel.fromEntity(entity: e).toJson())
          .toList(),
      'shippingTypes': shippingTypes
          .map((e) => ShippingTypeModel.fromEntity(entity: e).toJson())
          .toList(),
      'outputTypes': outputTypes
          .map((e) => OutputTypeModel.fromEntity(entity: e).toJson())
          .toList(),
      'companies': companies
          .map((e) => CompanyModel.fromEntity(company: e).toJson())
          .toList(),
      'operations': operations
          .map((e) => OperationModel.fromEntity(operation: e).toJson())
          .toList(),
      'negotiations': negotiations
          .map((e) => NegotiationModel.fromEntity(entity: e).toJson())
          .toList(),
    };
  }
}
