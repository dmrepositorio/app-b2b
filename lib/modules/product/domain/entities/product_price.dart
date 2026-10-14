// Package imports:
import 'package:equatable/equatable.dart';

// ignore: must_be_immutable
class ProductPrice extends Equatable {
  final num? productId;
  final num? pricingTableNumber;
  num? priceValue;
  num? basePrice;
  final num? pricingTableId;
  num? negotiationPrice;
  String? description;

  ProductPrice({
    required this.productId,
    required this.pricingTableNumber,
    this.pricingTableId,
    this.priceValue,
    this.basePrice,
    this.negotiationPrice,
    this.description,
  });

  bool get hasDiscount {
    return (basePrice != null && priceValue != null) &&
        (priceValue! < basePrice!);
  }

  int? get discountPercent {
    if (hasDiscount) {
      final discount = basePrice! - priceValue!;

      return ((discount / basePrice!) * 100).round();
    }

    return null;
  }

  @override
  List<Object?> get props => [
        pricingTableNumber,
        priceValue,
        productId,
        pricingTableId,
        basePrice,
        negotiationPrice,
        description,
      ];
}
