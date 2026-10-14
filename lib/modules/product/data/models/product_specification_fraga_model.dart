import 'package:app_jspecas/modules/product/domain/entities/product_specifications_fraga.dart';

class ProductSpecificationsFragaModel extends ProductSpecificationsFraga {
  const ProductSpecificationsFragaModel({
    String? category,
    String? description,
    String? value,
  }) : super(
          category: category,
          description: description,
          value: value,
        );

  factory ProductSpecificationsFragaModel.fromJson(Map<String, dynamic> json) {
    return ProductSpecificationsFragaModel(
      category: json['category'],
      description: json['description'],
      value: json['value'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category': category,
      'description': description,
      'value': value,
    };
  }

  factory ProductSpecificationsFragaModel.fromEntity(
    ProductSpecificationsFraga specifications,
  ) {
    return ProductSpecificationsFragaModel(
      category: specifications.category,
      description: specifications.description,
      value: specifications.value,
    );
  }
}
