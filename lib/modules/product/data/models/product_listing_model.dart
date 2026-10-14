import 'package:app_jspecas/modules/brand/data/models/brand_model.dart';
import 'package:app_jspecas/modules/category/data/models/category_model.dart';
import 'package:app_jspecas/modules/product/data/models/product_image_model.dart';
import 'package:app_jspecas/modules/product/data/models/product_physical_characteristics_model.dart';
import 'package:app_jspecas/modules/product/data/models/product_price_model.dart';
import 'package:app_jspecas/modules/product/data/models/product_storage_model.dart';
import 'package:app_jspecas/modules/product/data/models/promotion_model.dart';
import 'package:app_jspecas/modules/product/domain/entities/product.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_listing.dart';

class ProductListingModel extends ProductListing {
  const ProductListingModel({
    required super.id,
    required super.name,
    required super.application,
    required super.partNumber,
    required super.origin,
    required super.brand,
    required super.stock,
    required super.category,
    required super.categorySource,
    required super.promotion,
    required super.images,
    required super.price,
    required super.supplierReference,
    required super.storages,
    required super.physicalCharacteristics,
  });

  factory ProductListingModel.fromJson({required Map<String, dynamic> json}) {
    return ProductListingModel(
      id: json['codprod'],
      name: json['descrprod'],
      application: json['aplicacoes'],
      partNumber: json['part_number'],
      origin: ProductOrigin.values.firstWhere((e) => e.value == json['origem']),
      brand: BrandModel.fromJson(json: json['marca']),
      stock: json['estoque'],
      category: CategoryModel.fromJson(json: json['categoria']),
      categorySource: CategoryModel.fromJson(json: json['categoria_raiz']),
      promotion: json['promocao'] != null
          ? PromotionModel.fromJson(json: json['promocao'])
          : null,
      images: json['imagens'] != null
          ? (json['imagens'] as List)
              .map(
                (e) => ProductImageModel.fromJson(
                  json: e,
                ),
              )
              .toList()
          : [],
      price: json['preco'] != null
          ? ProductPriceModel.fromJson(
              json: json['preco'],
            )
          : null,
      supplierReference: json['refforn'],
      storages: json['estoque_filial'] != null
          ? (json['estoque_filial'] as List)
              .map(
                (e) => ProductStorageModel.fromJson(
                  json: e,
                ),
              )
              .toList()
          : [],
      physicalCharacteristics: json['caracteristicas_fisicas'] != null
          ? ProductPhysicalCharacteristicsModel.fromJson(
              json['caracteristicas_fisicas'],
            )
          : null,
    );
  }

  factory ProductListingModel.fromEntity(
      {required ProductListing productListing}) {
    return ProductListingModel(
      id: productListing.id,
      name: productListing.name,
      application: productListing.application,
      partNumber: productListing.partNumber,
      origin: productListing.origin,
      brand: BrandModel.fromEntity(brand: productListing.brand),
      stock: productListing.stock,
      category: CategoryModel.fromEntity(
        category: productListing.category,
      ),
      categorySource: CategoryModel.fromEntity(
        category: productListing.categorySource,
      ),
      promotion: productListing.promotion != null
          ? PromotionModel.fromEntity(promotion: productListing.promotion!)
          : null,
      images: productListing.images
          .map(
            (e) => ProductImageModel.fromEntity(productImage: e),
          )
          .toList(),
      price: productListing.price != null
          ? ProductPriceModel.fromEntity(productPrice: productListing.price!)
          : null,
      supplierReference: productListing.supplierReference,
      storages: productListing.storages
          .map(
            (e) => ProductStorageModel.fromEntity(productStorage: e),
          )
          .toList(),
      physicalCharacteristics: productListing.physicalCharacteristics,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'codprod': id,
      'descrprod': name,
      'aplicacoes': application,
      'part_number': partNumber,
      'origem': origin,
      'marca': BrandModel.fromEntity(
        brand: brand,
      ).toJson(),
      'estoque': stock,
      'categoria': CategoryModel.fromEntity(
        category: category,
      ).toJson(),
      'categoria_raiz': CategoryModel.fromEntity(
        category: categorySource,
      ).toJson(),
      'promocao': promotion != null
          ? PromotionModel.fromEntity(
              promotion: promotion!,
            ).toJson()
          : null,
      'imagens': images
          .map(
            (e) => ProductImageModel.fromEntity(
              productImage: e,
            ),
          )
          .toList(),
      'preco': price != null
          ? ProductPriceModel.fromEntity(productPrice: price!).toJson()
          : null,
      'refforn': supplierReference,
      'estoque_filial': storages
          .map(
            (e) => ProductStorageModel.fromEntity(
              productStorage: e,
            ),
          )
          .toList(),
      'caracteristicas_fisicas': physicalCharacteristics != null
          ? ProductPhysicalCharacteristicsModel.fromEntity(
              physicalCharacteristics!,
            ).toJson()
          : null,
    };
  }

  ProductListingModel? copyWith({
    String? id,
    String? name,
    String? application,
    String? partNumber,
    ProductOrigin? origin,
    BrandModel? brand,
    int? stock,
    CategoryModel? category,
    CategoryModel? categorySource,
    PromotionModel? promotion,
    List<ProductImageModel>? images,
    ProductPriceModel? price,
    String? supplierReference,
    List<ProductStorageModel>? storages,
    ProductPhysicalCharacteristicsModel? physicalCharacteristics,
  }) {
    return ProductListingModel(
      id: id ?? this.id,
      name: name ?? this.name,
      application: application ?? this.application,
      partNumber: partNumber ?? this.partNumber,
      origin: origin ?? this.origin,
      brand: brand ?? this.brand,
      stock: stock ?? this.stock,
      category: category ?? this.category,
      categorySource: categorySource ?? this.categorySource,
      promotion: promotion ?? this.promotion,
      images: images ?? this.images,
      price: price ?? this.price,
      supplierReference: supplierReference ?? this.supplierReference,
      storages: storages ?? this.storages,
      physicalCharacteristics:
          physicalCharacteristics ?? this.physicalCharacteristics,
    );
  }
}
