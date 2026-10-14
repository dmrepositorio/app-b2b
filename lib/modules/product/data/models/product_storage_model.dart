// Project imports:
import 'package:app_jspecas/modules/product/domain/entities/product_storage.dart';

class ProductStorageModel extends ProductStorage {
  const ProductStorageModel({
    required num? quantity,
    required num? reserved,
    required num? locationId,
    required String? locationDescription,
  }) : super(
          quantity: quantity,
          reserved: reserved,
          locationId: locationId,
          locationDescription: locationDescription,
        );

  factory ProductStorageModel.fromJson({required Map<String, dynamic> json}) {
    return ProductStorageModel(
      quantity: num.tryParse(json['disponivel'].toString()),
      reserved: num.tryParse(json['reservado'].toString()),
      locationId: num.tryParse(json['codlocal'].toString()),
      locationDescription: json['desc_local'],
    );
  }

  factory ProductStorageModel.fromEntity({
    required ProductStorage productStorage,
  }) {
    return ProductStorageModel(
      quantity: productStorage.quantity,
      reserved: productStorage.reserved,
      locationId: productStorage.locationId,
      locationDescription: productStorage.locationDescription,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'disponivel': quantity,
      'reservado': reserved,
      'codlocal': locationId,
      'desc_local': locationDescription,
    };
  }
}
