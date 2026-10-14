// Project imports:
import 'package:app_jspecas/modules/product/domain/entities/product_image.dart';

class ProductImageModel extends ProductImage {
  const ProductImageModel({
    num? id,
    String? url,
  }) : super(
          id: id,
          url: url,
        );

  factory ProductImageModel.fromJson({required Map<String, dynamic> json}) {
    return ProductImageModel(
      id: json['nomearq'],
      url: json['url'],
    );
  }

  factory ProductImageModel.fromEntity({required ProductImage productImage}) {
    return ProductImageModel(
      id: productImage.id,
      url: productImage.url,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'url': url,
    };
  }
}
