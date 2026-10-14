// Project imports:
import 'package:app_jspecas/modules/brand/data/models/brand_model.dart';
import 'package:app_jspecas/modules/brand/domain/entities/brand.dart';
import 'package:app_jspecas/modules/category/data/models/category_model.dart';
import 'package:app_jspecas/modules/category/domain/entities/category.dart';
import 'package:app_jspecas/modules/product/data/models/product_image_model.dart';
import 'package:app_jspecas/modules/product/data/models/product_physical_characteristics_model.dart';
import 'package:app_jspecas/modules/product/data/models/product_price_model.dart';
import 'package:app_jspecas/modules/product/data/models/product_specification_fraga_model.dart';
import 'package:app_jspecas/modules/product/data/models/product_storage_model.dart';
import 'package:app_jspecas/modules/product/data/models/promotion_model.dart';
import 'package:app_jspecas/modules/product/domain/entities/product.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_image.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_listing.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_physical_characteristics.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_price.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_specifications_fraga.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_storage.dart';
import 'package:app_jspecas/modules/product/domain/entities/promotion.dart';
import 'package:collection/collection.dart';

class ProductModel extends Product {
  const ProductModel({
    required String id,
    String? name,
    String? applications,
    String? partNumber,
    String? supplierReference,
    ProductOrigin? origin,
    int? stock,
    Brand? brand,
    Category? category,
    Promotion? promotion,
    List<ProductImage>? images,
    List<ProductStorage>? filialStorage,
    String? ncm,
    String? nbsCode,
    String? pnHistory,
    String? benefits,
    String? auxiliaryReference,
    int? warrantyPeriod,
    int? extendedWarrantyPeriod,
    String? curve,
    String? characteristics,
    String? complementaryDescription,
    num? maxDiscount,
    String? barcode,
    String? productDiscountGroup,
    ProductPhysicalCharacteristics? physicalCharacteristics,
    ProductPrice? price,
    List<ProductSpecificationsFraga>? productSpecificationsFraga,
  }) : super(
          id: id,
          name: name,
          applications: applications,
          partNumber: partNumber,
          supplierReference: supplierReference,
          origin: origin,
          stock: stock,
          brand: brand,
          category: category,
          promotion: promotion,
          images: images,
          filialStorage: filialStorage,
          ncm: ncm,
          nbsCode: nbsCode,
          pnHistory: pnHistory,
          benefits: benefits,
          auxiliaryReference: auxiliaryReference,
          warrantyPeriod: warrantyPeriod,
          extendedWarrantyPeriod: extendedWarrantyPeriod,
          curve: curve,
          characteristics: characteristics,
          complementaryDescription: complementaryDescription,
          maxDiscount: maxDiscount,
          barcode: barcode,
          productDiscountGroup: productDiscountGroup,
          price: price,
          physicalCharacteristics: physicalCharacteristics,
          productSpecificationsFraga: productSpecificationsFraga,
        );

  factory ProductModel.fromJson({required Map<String, dynamic> json}) {
    return ProductModel(
      id: json['codprod'].toString(),
      name: json['descrprod'],
      applications: json['aplicacoes'],
      partNumber: json['part_number'],
      supplierReference: json['refforn'],
      origin: ProductOrigin.values.firstWhereOrNull(
        (element) {
          return element.value == json['origem'];
        },
      ),
      stock: json['estoque'],
      brand: json['marca'] != null
          ? BrandModel.fromJson(json: json['marca'])
          : null,
      category: json['categoria'] != null
          ? CategoryModel.fromJson(json: json['categoria'])
          : null,
      promotion: json['promocao'] != null
          ? PromotionModel.fromJson(json: json['promocao'])
          : null,
      images: json['imagens'] != null
          ? json['imagens']
              .map<ProductImageModel>(
                (productImage) => ProductImageModel.fromJson(
                  json: productImage,
                ),
              )
              .toList()
          : [],
      filialStorage: json['estoque_filial'] != null
          ? json['estoque_filial']
              .map<ProductStorage>(
                (storage) => ProductStorageModel.fromJson(
                  json: storage,
                ),
              )
              .toList()
          : [],
      ncm: json['ncm'],
      nbsCode: json['cod_nbs'],
      pnHistory: json['historico_pn'],
      benefits: json['beneficios'],
      auxiliaryReference: json['reffor_aux'],
      warrantyPeriod: json['tempo_garantia'],
      extendedWarrantyPeriod: json['tempo_garantia_ext'],
      curve: json['curva'],
      characteristics: json['caracteristicas'],
      complementaryDescription: json['compldesc'],
      maxDiscount: json['descmax'],
      barcode: json['codbarras'],
      productDiscountGroup: json['grupodescprod'],
      price: json['precificacao'] != null
          ? ProductPriceModel.fromJson(json: json['precificacao'])
          : null,
      physicalCharacteristics: json['caracteristicas_fisicas'] != null
          ? ProductPhysicalCharacteristicsModel.fromJson(
              json['caracteristicas_fisicas'])
          : null,
      productSpecificationsFraga: json['especificacoes_fraga'] != null
          ? json['especificacoes_fraga']
              .map<ProductSpecificationsFraga>(
                (specification) => ProductSpecificationsFragaModel.fromJson(
                  specification,
                ),
              )
              .toList()
          : [],
    );
  }

  factory ProductModel.fromEntity(Product product) {
    return ProductModel(
      id: product.id,
      name: product.name,
      applications: product.applications,
      partNumber: product.partNumber,
      supplierReference: product.supplierReference,
      origin: product.origin,
      stock: product.stock,
      brand: product.brand != null
          ? BrandModel.fromEntity(brand: product.brand!)
          : null,
      category: product.category != null
          ? CategoryModel.fromEntity(category: product.category!)
          : null,
      promotion: product.promotion != null
          ? PromotionModel.fromEntity(promotion: product.promotion!)
          : null,
      images: product.images
          ?.map((productImage) =>
              ProductImageModel.fromEntity(productImage: productImage))
          .toList(),
      filialStorage: product.filialStorage
          ?.map(
            (storage) =>
                ProductStorageModel.fromEntity(productStorage: storage),
          )
          .toList(),
      ncm: product.ncm,
      nbsCode: product.nbsCode,
      pnHistory: product.pnHistory,
      benefits: product.benefits,
      auxiliaryReference: product.auxiliaryReference,
      warrantyPeriod: product.warrantyPeriod,
      extendedWarrantyPeriod: product.extendedWarrantyPeriod,
      curve: product.curve,
      characteristics: product.characteristics,
      complementaryDescription: product.complementaryDescription,
      maxDiscount: product.maxDiscount,
      barcode: product.barcode,
      productDiscountGroup: product.productDiscountGroup,
      price: product.price != null
          ? ProductPriceModel.fromEntity(productPrice: product.price!)
          : null,
      physicalCharacteristics: product.physicalCharacteristics != null
          ? ProductPhysicalCharacteristicsModel.fromEntity(
              product.physicalCharacteristics!)
          : null,
      productSpecificationsFraga: product.productSpecificationsFraga
          ?.map(
            (specification) =>
                ProductSpecificationsFragaModel.fromEntity(specification),
          )
          .toList(),
    );
  }

  factory ProductModel.fromProductListing({
    required ProductListing productListing,
  }) {
    return ProductModel(
      id: productListing.id,
      name: productListing.name,
      partNumber: productListing.partNumber,
      filialStorage: productListing.storages.isEmpty
          ? null
          : productListing.storages.map((e) {
              return ProductStorageModel.fromEntity(
                productStorage: e,
              );
            }).toList(),
      brand: productListing.brand,
      category: productListing.category,
      images: productListing.images.map((e) {
        return ProductImageModel.fromEntity(productImage: e);
      }).toList(),
      promotion: productListing.promotion != null
          ? PromotionModel.fromEntity(promotion: productListing.promotion!)
          : null,
      origin: productListing.origin,
      price: productListing.price != null
          ? ProductPriceModel.fromEntity(productPrice: productListing.price!)
          : null,
      physicalCharacteristics: productListing.physicalCharacteristics,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'codprod': id,
      'descrprod': name,
      'aplicacoes': applications,
      'part_number': partNumber,
      'refforn': supplierReference,
      'origem': origin?.value,
      'estoque': stock,
      'marca':
          brand != null ? BrandModel.fromEntity(brand: brand!).toJson() : null,
      'categoria': category != null
          ? CategoryModel.fromEntity(category: category!).toJson()
          : null,
      'promocao':
          promotion != null ? (promotion as PromotionModel).toJson() : null,
      'imagens': images != null
          ? (images as List<ProductImageModel>)
              .map((productImage) => productImage.toJson())
              .toList()
          : [],
      'ncm': ncm,
      'cod_nbs': nbsCode,
      'historico_pn': pnHistory,
      'beneficios': benefits,
      'reffor_aux': auxiliaryReference,
      'tempo_garantia': warrantyPeriod,
      'tempo_garantia_ext': extendedWarrantyPeriod,
      'curva': curve,
      'caracteristicas': characteristics,
      'compldesc': complementaryDescription,
      'descmax': maxDiscount,
      'codbarras': barcode,
      'grupodescprod': productDiscountGroup,
      'precificacao':
          price != null ? (price as ProductPriceModel).toJson() : null,
      'caracteristicas_fisicas': physicalCharacteristics != null
          ? (physicalCharacteristics as ProductPhysicalCharacteristicsModel)
              .toJson()
          : null,
      'especificacoes_fraga': productSpecificationsFraga != null
          ? (productSpecificationsFraga!)
              .map((specification) =>
                  ProductSpecificationsFragaModel.fromEntity(specification)
                      .toJson())
              .toList()
          : [],
    };
  }

  ProductModel copyWith({
    String? id,
    String? name,
    String? applications,
    String? partNumber,
    String? supplierReference,
    ProductOrigin? origin,
    int? stock,
    Brand? brand,
    Category? category,
    Promotion? promotion,
    List<ProductImage>? images,
    String? ncm,
    String? nbsCode,
    String? pnHistory,
    String? benefits,
    String? auxiliaryReference,
    int? warrantyPeriod,
    int? extendedWarrantyPeriod,
    String? curve,
    String? characteristics,
    String? complementaryDescription,
    double? maxDiscount,
    String? barcode,
    String? productDiscountGroup,
    ProductPrice? price,
    List<ProductStorage>? filialStorage,
    ProductPhysicalCharacteristics? physicalCharacteristics,
    List<ProductSpecificationsFraga>? productSpecificationsFraga,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      applications: applications ?? this.applications,
      partNumber: partNumber ?? this.partNumber,
      supplierReference: supplierReference ?? this.supplierReference,
      origin: origin ?? this.origin,
      stock: stock ?? this.stock,
      brand: brand ?? this.brand,
      category: category ?? this.category,
      promotion: promotion ?? this.promotion,
      images: images ?? this.images,
      ncm: ncm ?? this.ncm,
      nbsCode: nbsCode ?? this.nbsCode,
      pnHistory: pnHistory ?? this.pnHistory,
      benefits: benefits ?? this.benefits,
      auxiliaryReference: auxiliaryReference ?? this.auxiliaryReference,
      warrantyPeriod: warrantyPeriod ?? this.warrantyPeriod,
      extendedWarrantyPeriod:
          extendedWarrantyPeriod ?? this.extendedWarrantyPeriod,
      curve: curve ?? this.curve,
      characteristics: characteristics ?? this.characteristics,
      complementaryDescription:
          complementaryDescription ?? this.complementaryDescription,
      maxDiscount: maxDiscount ?? this.maxDiscount,
      barcode: barcode ?? this.barcode,
      productDiscountGroup: productDiscountGroup ?? this.productDiscountGroup,
      price: price ?? this.price,
      filialStorage: filialStorage ?? this.filialStorage,
      physicalCharacteristics:
          physicalCharacteristics ?? this.physicalCharacteristics,
      productSpecificationsFraga:
          productSpecificationsFraga ?? this.productSpecificationsFraga,
    );
  }

  @override
  String toString() {
    return 'ProductModel(id: $id, name: $name, partNumber: $partNumber, stock: $stock)';
  }
}
