// Package imports:
import 'package:equatable/equatable.dart';

// Project imports:
import 'package:app_jspecas/modules/company/domain/entities/company.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/domain/entities/negotiation.dart';
import 'package:app_jspecas/modules/order/modules/operation/domain/entities/operation.dart';
import 'package:app_jspecas/modules/order/modules/output_type/domain/entities/output_type.dart';
import 'package:app_jspecas/modules/shipping/domain/entities/shipping_option.dart';
import 'package:app_jspecas/modules/shipping/domain/entities/shipping_type.dart';

class OrderInfo extends Equatable {
  final List<ShippingOption> shippingOptions;
  final List<ShippingType> shippingTypes;
  final List<OutputType> outputTypes;
  final List<Company> companies;
  final List<Operation> operations;
  final List<Negotiation> negotiations;

  const OrderInfo({
    required this.shippingOptions,
    required this.shippingTypes,
    required this.outputTypes,
    required this.companies,
    required this.operations,
    required this.negotiations,
  });

  @override
  List<Object?> get props => [
        shippingOptions,
        shippingTypes,
        outputTypes,
        companies,
        operations,
        negotiations,
      ];
}
