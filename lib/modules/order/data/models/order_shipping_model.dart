// Project imports:
import 'package:app_jspecas/modules/order/domain/entities/order_shipping.dart';
import 'package:app_jspecas/modules/shipping/data/models/shipping_company_model.dart';
import 'package:app_jspecas/modules/shipping/data/models/shipping_option_model.dart';
import 'package:app_jspecas/modules/shipping/data/models/shipping_type_model.dart';

// ignore: must_be_immutable
class OrderShippingModel extends OrderShipping {
  OrderShippingModel({
    final num? price,
    final ShippingOptionModel? shippingOption,
    final ShippingTypeModel? shippingType,
    final ShippingCompanyModel? shippingCompany,
  }) : super(
          shippingCompany: shippingCompany,
          shippingOption: shippingOption,
          shippingType: shippingType,
          price: price,
        );

  factory OrderShippingModel.fromJson({required Map<String, dynamic> json}) {
    return OrderShippingModel(
      price: num.tryParse(json['vlrfrete'].toString()),
      shippingOption: json['cif_fob'] != null
          ? ShippingOptionModel.fromJson(json: json['cif_fob'])
          : null,
      shippingType: json['tip_frete'] != null
          ? ShippingTypeModel.fromJson(json: json['tip_frete'])
          : null,
      shippingCompany: json['transportadora'] != null
          ? ShippingCompanyModel.fromJson(json: json['transportadora'])
          : null,
    );
  }

  factory OrderShippingModel.fromEntity({required OrderShipping entity}) {
    return OrderShippingModel(
      shippingCompany: entity.shippingCompany != null
          ? ShippingCompanyModel.fromEntity(entity: entity.shippingCompany!)
          : null,
      shippingOption: entity.shippingOption != null
          ? ShippingOptionModel.fromEntity(entity: entity.shippingOption!)
          : null,
      shippingType: entity.shippingType != null
          ? ShippingTypeModel.fromEntity(entity: entity.shippingType!)
          : null,
      price: entity.price,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'vlrfrete': price,
      'cif_fob': shippingOption != null
          ? ShippingOptionModel.fromEntity(entity: shippingOption!).toJson()
          : null,
      'tip_frete': shippingType != null
          ? ShippingTypeModel.fromEntity(entity: shippingType!).toJson()
          : null,
      'transportadora': shippingCompany != null
          ? ShippingCompanyModel.fromEntity(entity: shippingCompany!).toJson()
          : null,
    };
  }
}
