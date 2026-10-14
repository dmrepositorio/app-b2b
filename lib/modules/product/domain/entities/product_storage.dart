// Package imports:
import 'package:equatable/equatable.dart';

class ProductStorage extends Equatable {
  final num? quantity;
  final num? reserved;
  final num? locationId;
  final String? locationDescription;

  const ProductStorage({
    this.quantity,
    this.reserved,
    this.locationId,
    this.locationDescription,
  });

  num get availableStorage => quantity ?? 0;

  bool get emptyStorage => quantity == reserved;

  @override
  List<Object?> get props => [
        quantity,
        reserved,
        locationId,
        locationDescription,
      ];
}
