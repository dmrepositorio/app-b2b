// Project imports:
import 'package:app_jspecas/modules/product/data/models/product_company_storage_model.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_storage_availability.dart';

class ProductStorageAvailabilityModel extends ProductStorageAvailability {
  const ProductStorageAvailabilityModel({
    required num totalStorage,
    required num totalReserved,
    required num totalAvailable,
    required List<ProductCompanyStorageModel> companyStorages,
  }) : super(
          totalStorage: totalStorage,
          totalReserved: totalReserved,
          totalAvailable: totalAvailable,
          companyStorages: companyStorages,
        );

  factory ProductStorageAvailabilityModel.fromJson(
      {required Map<String, dynamic> json}) {
    return ProductStorageAvailabilityModel(
      totalStorage: json['total'],
      totalReserved: json['total_reservado'],
      totalAvailable: json['total_disponivel'],
      companyStorages: json['estoques'] != []
          ? (json['estoques'] as List)
              .map(
                (companyStorage) =>
                    ProductCompanyStorageModel.fromJson(json: companyStorage),
              )
              .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total': totalStorage,
      'total_reservado': totalReserved,
      'total_disponivel': totalAvailable,
      'estoques': companyStorages
          .map((companyStorage) => ProductCompanyStorageModel.fromEntity(
                entity: companyStorage,
              ).toJson())
          .toList(),
    };
  }
}
