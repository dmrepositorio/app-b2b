// Package imports:
import 'package:app_jspecas/modules/brand/domain/entities/brand.dart';
import 'package:app_jspecas/modules/category/domain/entities/category.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_physical_characteristics.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_specifications_fraga.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_storage.dart';
import 'package:app_jspecas/modules/product/domain/entities/promotion.dart';
import 'package:equatable/equatable.dart';

// Project imports:
import 'package:app_jspecas/modules/product/domain/entities/product_price.dart';
import 'product_image.dart';

enum ProductOrigin {
  js,
  fraga,
}

extension ProductOriginExtension on ProductOrigin {
  String get value {
    switch (this) {
      case ProductOrigin.js:
        return 'js';
      case ProductOrigin.fraga:
        return 'fraga';
    }
  }
}

class Product extends Equatable {
  final String id;
  final String? name;
  final String? applications;
  final String? partNumber;
  final String? supplierReference;
  final ProductOrigin? origin;
  final int? stock;
  final Brand? brand;
  final Category? category;
  final Promotion? promotion;
  final List<ProductImage>? images;
  final List<ProductStorage>? filialStorage;
  final String? ncm;
  final String? nbsCode;
  final String? pnHistory;
  final String? benefits;
  final String? auxiliaryReference;
  final int? warrantyPeriod;
  final int? extendedWarrantyPeriod;
  final String? curve;
  final String? characteristics;
  final String? complementaryDescription;
  final num? maxDiscount;
  final String? barcode;
  final String? productDiscountGroup;
  final ProductPhysicalCharacteristics? physicalCharacteristics;
  final ProductPrice? price;
  final List<ProductSpecificationsFraga>? productSpecificationsFraga;

  const Product({
    required this.id,
    this.name,
    this.applications,
    this.partNumber,
    this.supplierReference,
    this.origin,
    this.stock,
    this.brand,
    this.category,
    this.promotion,
    this.images,
    this.filialStorage,
    this.ncm,
    this.nbsCode,
    this.pnHistory,
    this.benefits,
    this.auxiliaryReference,
    this.warrantyPeriod,
    this.extendedWarrantyPeriod,
    this.curve,
    this.price,
    this.characteristics,
    this.complementaryDescription,
    this.maxDiscount,
    this.barcode,
    this.productDiscountGroup,
    this.physicalCharacteristics,
    this.productSpecificationsFraga,
  });

  int get availableStorage {
    if (filialStorage != null && filialStorage!.isNotEmpty) {
      int stock = 0;
      for (final filialStock in filialStorage!) {
        stock += int.tryParse(filialStock.availableStorage.toString()) ?? 0;
      }
      return stock;
    }
    return 0;
  }

  int get reservedStorage {
    if (filialStorage != null && filialStorage!.isNotEmpty) {
      int stockReserved = 0;
      for (final filialStock in filialStorage!) {
        stockReserved += int.tryParse(filialStock.reserved.toString()) ?? 0;
      }
      return stockReserved;
    }
    return 0;
  }

  bool get canAddToCart => (price?.negotiationPrice != null &&
      (filialStorage != null && filialStorage!.isNotEmpty) &&
      price?.negotiationPrice != 0.0 &&
      availableStorage > 0);

  bool get hasStorage => availableStorage > 0;

  String get realId {
    return id.toString();
  }

  bool get hasTraits {
    return pnHistory != null ||
        applications != null ||
        characteristics != null ||
        benefits != null ||
        complementaryDescription != null ||
        brand?.description != null ||
        physicalCharacteristics?.grossWeight != null ||
        maxDiscount != null ||
        supplierReference != null ||
        productDiscountGroup != null ||
        barcode != null ||
        nbsCode != null ||
        auxiliaryReference != null ||
        ncm != null;
  }

  @override
  List<Object?> get props => [
        id,
        name,
        applications,
        partNumber,
        supplierReference,
        origin,
        stock,
        brand,
        category,
        promotion,
        images,
        filialStorage,
        ncm,
        nbsCode,
        pnHistory,
        benefits,
        auxiliaryReference,
        warrantyPeriod,
        extendedWarrantyPeriod,
        curve,
        characteristics,
        complementaryDescription,
        maxDiscount,
        barcode,
        productDiscountGroup,
        price,
        physicalCharacteristics,
        productSpecificationsFraga,
      ];
}
