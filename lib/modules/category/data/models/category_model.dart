import 'package:app_jspecas/modules/category/domain/entities/category.dart';

class CategoryModel extends Category {
  const CategoryModel({
    required super.id,
    required super.parentId,
    required super.description,
  });

  factory CategoryModel.fromJson({required Map<String, dynamic> json}) {
    return CategoryModel(
      id: json['codigo'],
      parentId: json['categoria_pai'],
      description: json['descricao'],
    );
  }

  factory CategoryModel.fromEntity({
    required Category category,
  }) {
    return CategoryModel(
      id: category.id,
      parentId: category.parentId,
      description: category.description,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'codigo': id,
      'categoria_pai': parentId,
      'descricao': description,
    };
  }
}
