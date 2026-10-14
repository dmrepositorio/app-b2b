// Package imports:
import 'package:equatable/equatable.dart';

class ProductLastPrice extends Equatable {
  final num? id;
  final double? totalPrice;
  final double? unitPrice;
  final int? quantity;
  final DateTime? updatedAt;

  const ProductLastPrice({
    this.id,
    this.totalPrice,
    this.unitPrice,
    this.quantity,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [
        id,
        totalPrice,
        unitPrice,
        quantity,
        updatedAt,
      ];
}
