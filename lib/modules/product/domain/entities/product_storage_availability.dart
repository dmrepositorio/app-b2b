// Package imports:
import 'package:equatable/equatable.dart';

// Project imports:
import 'package:app_jspecas/modules/product/domain/entities/product_company_storage.dart';

class ProductStorageAvailability extends Equatable {
  final num totalStorage;
  final num totalReserved;
  final num totalAvailable;
  final List<ProductCompanyStorage> companyStorages;

  const ProductStorageAvailability({
    required this.totalStorage,
    required this.totalReserved,
    required this.totalAvailable,
    required this.companyStorages,
  });

  @override
  List<Object?> get props => [
        totalStorage,
        totalReserved,
        totalAvailable,
        companyStorages,
      ];
}
