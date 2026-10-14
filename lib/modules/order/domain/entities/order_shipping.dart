// Package imports:
import 'package:equatable/equatable.dart';

// Project imports:
import 'package:app_jspecas/modules/shipping/domain/entities/shipping_company.dart';
import 'package:app_jspecas/modules/shipping/domain/entities/shipping_option.dart';
import 'package:app_jspecas/modules/shipping/domain/entities/shipping_type.dart';

// ignore: must_be_immutable
class OrderShipping extends Equatable {
  ShippingCompany? shippingCompany;
  ShippingOption? shippingOption;
  ShippingType? shippingType;
  num? price;

  OrderShipping({
    this.shippingCompany,
    this.shippingOption,
    this.shippingType,
    this.price,
  });

  @override
  List<Object?> get props => [
        shippingCompany,
        shippingOption,
        shippingType,
        price,
      ];
}
