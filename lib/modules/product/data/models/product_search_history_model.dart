// Project imports:
import 'package:app_jspecas/modules/product/domain/entities/product_search_history.dart';

class ProductSearchHistoryModel extends ProductSearchHistory {
  const ProductSearchHistoryModel({
    required super.product,
    required super.createdAt,
  });

  factory ProductSearchHistoryModel.fromJson(
      {required Map<String, dynamic> json}) {
    return ProductSearchHistoryModel(
      product: json['product'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  factory ProductSearchHistoryModel.fromEntity(ProductSearchHistory entity) {
    return ProductSearchHistoryModel(
      product: entity.product,
      createdAt: entity.createdAt,
    );
  }

  /// Versões antigas guardavam busca por placa (1) e por veículo (2), que não
  /// existem mais: repetir como texto não acharia nada.
  static bool ehBuscaDeProduto(Map<String, dynamic> json) =>
      (json['searchType'] ?? 0) == 0;

  Map<String, dynamic> toJson() {
    return {
      'product': product,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
