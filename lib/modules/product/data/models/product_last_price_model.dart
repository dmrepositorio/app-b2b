import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_last_price.dart';
import 'package:brasil_fields/brasil_fields.dart';
import 'package:intl/intl.dart';

class ProductLastPriceModel extends ProductLastPrice {
  const ProductLastPriceModel({
    final num? id,
    final double? totalPrice,
    final double? unitPrice,
    final int? quantity,
    final DateTime? updatedAt,
  }) : super(
          id: id,
          totalPrice: totalPrice,
          unitPrice: unitPrice,
          quantity: quantity,
          updatedAt: updatedAt,
        );

  factory ProductLastPriceModel.fromJson(Map<String, dynamic> json) {
    return ProductLastPriceModel(
      id: json['nunota'] as num?,
      totalPrice: (json['vlrtot'] as num?)?.toDouble(),
      unitPrice: (json['vlrunit'] as num?)?.toDouble(),
      quantity: json['qtdneg'] as int?,
      updatedAt: json['dtalter'] != null
          ? Helpers.stringToDateTime(json['dtalter'], withTime: true)
          : null,
    );
  }

  factory ProductLastPriceModel.fromEntity(ProductLastPrice entity) {
    return ProductLastPriceModel(
      id: entity.id,
      totalPrice: entity.totalPrice,
      unitPrice: entity.unitPrice,
      quantity: entity.quantity,
      updatedAt: entity.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nunota': id,
      'vlrtot': totalPrice,
      'vlrunit': unitPrice,
      'qtdneg': quantity,
      'dtalter': Helpers.dateTimeToString(updatedAt, withTime: true),
    };
  }

  ProductLastPrice toEntity() {
    return ProductLastPrice(
      id: id,
      totalPrice: totalPrice,
      unitPrice: unitPrice,
      quantity: quantity,
      updatedAt: updatedAt,
    );
  }

  bool get isValidLastPrice {
    return id != null &&
        unitPrice != null &&
        quantity != null &&
        updatedAt != null;
  }

  String? get totalPriceFormatted =>
      UtilBrasilFields.obterReal(totalPrice ?? 0.0);
  String? get unityPriceFormatted =>
      UtilBrasilFields.obterReal(unitPrice ?? 0.0);

  String? get dateOfPurchaseFormatted {
    DateFormat outputFormat = DateFormat("d 'de' MMMM 'de' y", 'pt_BR');
    if (updatedAt != null) {
      return outputFormat.format(updatedAt!);
    }
    return null;
  }
}
