import 'package:equatable/equatable.dart';

class ProductSpecificationsFraga extends Equatable {
  final String? category;
  final String? description;
  final String? value;

  const ProductSpecificationsFraga({
    this.category,
    this.description,
    this.value,
  });

  @override
  List<Object?> get props => [
        category,
        description,
        value,
      ];
}
