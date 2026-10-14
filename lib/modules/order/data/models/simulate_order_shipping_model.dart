import 'package:app_jspecas/modules/order/domain/entities/simulate_order_shipping.dart';
import 'package:app_jspecas/modules/shipping/data/models/shipping_company_model.dart';

class SimulateOrderShippingModel extends SimulateOrderShipping {
  const SimulateOrderShippingModel({
    required super.simulateId,
    super.nunota,
    required super.companyShipping,
    super.departureDate,
    super.arrivalDate,
    required super.price,
    super.workingDays,
    super.isOwnShipping,
  });

  factory SimulateOrderShippingModel.fromJson(Map<String, dynamic> json) {
    return SimulateOrderShippingModel(
      simulateId: json['cotid'],
      nunota: json['nunota'],
      companyShipping: ShippingCompanyModel.fromJson(json: json['empresa']),
      departureDate: json['dtpartida'] != null
          ? DateTime.tryParse(json['dtpartida'])
          : null,
      arrivalDate: json['dtchegada'] != null
          ? DateTime.tryParse(json['dtchegada'])
          : null,
      price: json['custo'],
      workingDays: json['dias_uteis'],
      isOwnShipping: json['proprio'],
    );
  }

  factory SimulateOrderShippingModel.fromEntity(SimulateOrderShipping entity) {
    return SimulateOrderShippingModel(
      simulateId: entity.simulateId,
      nunota: entity.nunota,
      companyShipping: ShippingCompanyModel.fromEntity(
        entity: entity.companyShipping,
      ),
      departureDate: entity.departureDate,
      arrivalDate: entity.arrivalDate,
      price: entity.price,
      workingDays: entity.workingDays,
      isOwnShipping: entity.isOwnShipping,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'simulateId': simulateId,
      'nunota': nunota,
      'simulateBrandOrderShipping': companyShipping.toJson(),
      'departureDate': departureDate?.toIso8601String(),
      'arrivalDate': arrivalDate?.toIso8601String(),
      'price': price,
      'workingDays': workingDays,
      'proprio': isOwnShipping,
    };
  }
}
