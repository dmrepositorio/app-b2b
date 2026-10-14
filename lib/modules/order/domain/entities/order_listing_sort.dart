import 'package:app_jspecas/modules/product/domain/usecases/search_products.dart';
import 'package:equatable/equatable.dart';

enum SortField { date, price, alphabetic }

extension SortFieldExtension on SortField {
  String get value {
    switch (this) {
      case SortField.date:
        return 'date';
      case SortField.price:
        return 'price';
      case SortField.alphabetic:
        return 'alphabetic';
    }
  }
}

class OrderListingSort extends Equatable {
  final SortField? sortField;
  final SortType? sortFieldType;

  const OrderListingSort({
    required this.sortField,
    required this.sortFieldType,
  });

  @override
  List<Object?> get props => [sortField, sortFieldType];
}
