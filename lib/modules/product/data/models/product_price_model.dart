// Project imports:
import 'package:app_jspecas/modules/product/domain/entities/product_price.dart';

// ignore: must_be_immutable
class ProductPriceModel extends ProductPrice {
  ProductPriceModel({
    num? productId,
    num? pricingTableNumber,
    num? pricingTableId,
    num? priceValue,
    num? basePrice,
    num? negotiationPrice,
    String? description,
  }) : super(
          productId: productId,
          pricingTableNumber: pricingTableNumber,
          priceValue: priceValue,
          pricingTableId: pricingTableId,
          basePrice: basePrice,
          description: description,
          negotiationPrice: negotiationPrice,
        );

  factory ProductPriceModel.fromJson({required Map<String, dynamic> json}) {
    return ProductPriceModel(
      productId: num.tryParse(json['codprod'].toString()),
      pricingTableNumber: num.tryParse(json['nutab'].toString()),
      priceValue: num.tryParse(json['valor'].toString()),
      basePrice: num.tryParse(json['valor_base'].toString()),
      pricingTableId: num.tryParse(json['codtab'].toString()),
      negotiationPrice: num.tryParse(json['valor_negociacao'].toString()),
      description: json['descricao'],
    );
  }

  factory ProductPriceModel.fromEntity({required ProductPrice productPrice}) {
    return ProductPriceModel(
      productId: productPrice.productId,
      pricingTableNumber: productPrice.pricingTableNumber,
      priceValue: productPrice.priceValue,
      basePrice: productPrice.basePrice,
      pricingTableId: productPrice.pricingTableId,
      negotiationPrice: productPrice.negotiationPrice,
      description: productPrice.description,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'codprod': productId,
      'nutab': pricingTableNumber,
      'valor': priceValue,
      'valor_base': basePrice,
      'codtab': pricingTableId,
      'valor_negociacao': negotiationPrice,
      'descricao': description,
    };
  }

  ProductPriceModel? copyWith({
    num? productId,
    num? pricingTableNumber,
    num? pricingTableId,
    num? priceValue,
    num? basePrice,
    num? negotiationPrice,
    String? description,
  }) {
    return ProductPriceModel(
      productId: productId ?? this.productId,
      pricingTableNumber: pricingTableNumber ?? this.pricingTableNumber,
      priceValue: priceValue ?? this.priceValue,
      pricingTableId: pricingTableId ?? this.pricingTableId,
      basePrice: basePrice ?? this.basePrice,
      negotiationPrice: negotiationPrice ?? this.negotiationPrice,
      description: description ?? this.description,
    );
  }
}
