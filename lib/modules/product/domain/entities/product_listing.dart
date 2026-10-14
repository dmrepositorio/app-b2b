import 'package:app_jspecas/modules/brand/domain/entities/brand.dart';
import 'package:app_jspecas/modules/category/domain/entities/category.dart';
import 'package:app_jspecas/modules/product/domain/entities/product.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_image.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_physical_characteristics.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_price.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_storage.dart';
import 'package:app_jspecas/modules/product/domain/entities/promotion.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

enum SearchProductListingType {
  name,
  id,
  brand,
  partNumber,
}

extension SearchProductListingTypeExtension on SearchProductListingType {
  String get value {
    switch (this) {
      case SearchProductListingType.id:
        return 'codigo';
      case SearchProductListingType.partNumber:
        return 'part_number';
      case SearchProductListingType.name:
        return 'nome';
      case SearchProductListingType.brand:
        return 'marca';
    }
  }

  String get label {
    switch (this) {
      case SearchProductListingType.name:
        return 'Todos';
      case SearchProductListingType.partNumber:
        return 'Part Number';
      case SearchProductListingType.id:
        return 'Código';
      case SearchProductListingType.brand:
        return 'Marca';
    }
  }

  IconData get icon {
    switch (this) {
      case SearchProductListingType.id:
        return Icons.filter_1;
      case SearchProductListingType.partNumber:
        return Icons.settings_applications_outlined;
      case SearchProductListingType.name:
        return Icons.search;
      case SearchProductListingType.brand:
        return Icons.store_mall_directory_rounded;
    }
  }
}

class ProductListing extends Equatable {
  final String id;
  final String name;
  final String application;
  final String? partNumber;
  final ProductOrigin origin;
  final Brand brand;
  final int stock;
  final Category category;
  final Category categorySource;
  final Promotion? promotion;
  final List<ProductImage> images;
  final ProductPrice? price;
  final String? supplierReference;
  final List<ProductStorage> storages;
  final ProductPhysicalCharacteristics? physicalCharacteristics;

  const ProductListing({
    required this.id,
    required this.name,
    required this.application,
    required this.partNumber,
    required this.origin,
    required this.brand,
    required this.stock,
    required this.category,
    required this.categorySource,
    required this.promotion,
    required this.images,
    required this.price,
    this.supplierReference,
    required this.storages,
    required this.physicalCharacteristics,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        application,
        partNumber,
        origin,
        brand,
        stock,
        category,
        categorySource,
        promotion,
        images,
        price,
        supplierReference,
        storages,
        physicalCharacteristics,
      ];
}
