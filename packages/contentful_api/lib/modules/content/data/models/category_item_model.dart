import 'package:contentful_api/core/model/mapping/mapping_entrys.dart';

class CategoryItemModel {
  CategoryItemModel({
    this.idCategory = '',
    this.urlImage,
    this.backgroundColor,
    this.borderColor,
    this.iconColor,
    this.title = '',
    this.isActive = true,
  });

  final String idCategory;
  final String? urlImage;
  final String? backgroundColor;
  final String? borderColor;
  final String? iconColor;
  final String title;
  final bool isActive;

  factory CategoryItemModel.fromEntry(
    Entry entry,
    Asset? asset,
  ) {
    return CategoryItemModel();
  }
}
