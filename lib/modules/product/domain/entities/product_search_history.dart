// Package imports:
import 'package:equatable/equatable.dart';

class ProductSearchHistory extends Equatable {
  final String product;
  final DateTime createdAt;

  const ProductSearchHistory({
    required this.product,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [product, createdAt];
}
