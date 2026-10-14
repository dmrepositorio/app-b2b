import 'package:app_jspecas/modules/customer/domain/entities/customer_indicator.dart';

class CustomerGroupIndicatorsModel extends CustomerGroupIndicators {
  const CustomerGroupIndicatorsModel({
    required super.limits,
    required super.indicators,
    required super.paymentOptions,
  });

  factory CustomerGroupIndicatorsModel.fromJson(Map<String, dynamic> json) {
    return CustomerGroupIndicatorsModel(
      limits: json['limits'] != null
          ? (json['limits'] as List<dynamic>)
              .map((e) =>
                  CustomerIndicatorModel.fromJson(e as Map<String, dynamic>))
              .toList()
          : [],
      indicators: json['indicators'] != null
          ? (json['indicators'] as List<dynamic>)
              .map((e) =>
                  CustomerIndicatorModel.fromJson(e as Map<String, dynamic>))
              .toList()
          : [],
      paymentOptions: json['paymentOption'] != null
          ? (json['paymentOption'] as List<dynamic>)
              .map((e) =>
                  CustomerIndicatorModel.fromJson(e as Map<String, dynamic>))
              .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'limits': limits
          .map((e) => CustomerIndicatorModel.fromEntity(e).toJson())
          .toList(),
      'indicators': indicators
          .map((e) => CustomerIndicatorModel.fromEntity(e).toJson())
          .toList(),
      'paymentOptions': paymentOptions
          .map((e) => CustomerIndicatorModel.fromEntity(e).toJson())
          .toList(),
    };
  }

  factory CustomerGroupIndicatorsModel.fromEntity(
      CustomerGroupIndicators entity) {
    return CustomerGroupIndicatorsModel(
      limits: entity.limits,
      indicators: entity.indicators,
      paymentOptions: entity.paymentOptions,
    );
  }
}

class CustomerIndicatorModel extends CustomerIndicator {
  const CustomerIndicatorModel({
    required super.indicator,
    required super.value,
    required super.codparc,
  });

  factory CustomerIndicatorModel.fromJson(Map<String, dynamic> json) {
    return CustomerIndicatorModel(
      indicator: json['indicador'],
      value: json['valor'],
      codparc: json['codparc'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'indicador': indicator,
      'valor': value,
      'codparc': codparc,
    };
  }

  factory CustomerIndicatorModel.fromEntity(CustomerIndicator entity) {
    return CustomerIndicatorModel(
      indicator: entity.indicator,
      value: entity.value,
      codparc: entity.codparc,
    );
  }
}
