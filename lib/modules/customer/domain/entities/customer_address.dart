// Package imports:
import 'package:equatable/equatable.dart';

class CustomerAddress extends Equatable {
  final String? postalCode;
  final num? cityId;
  final num? neighborhoodId;
  final num? id;
  final String? number;
  final String? complement;

  const CustomerAddress({
    required this.postalCode,
    required this.cityId,
    required this.neighborhoodId,
    required this.id,
    required this.number,
    required this.complement,
  });

  @override
  List<Object?> get props => [
        postalCode,
        cityId,
        neighborhoodId,
        id,
        number,
        complement,
      ];
}
