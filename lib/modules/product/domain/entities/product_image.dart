// Package imports:
import 'package:equatable/equatable.dart';

class ProductImage extends Equatable {
  final num? id;
  final String? url;

  const ProductImage({
    this.id,
    this.url,
  });

  @override
  List<Object?> get props => [
        id,
        url,
      ];
}
