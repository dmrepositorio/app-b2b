// Package imports:
import 'package:equatable/equatable.dart';

class ShippingCompany extends Equatable {
  final num? id;
  final String? corporateName;
  final String? document;

  const ShippingCompany({
    required this.id,
    required this.corporateName,
    required this.document,
  });

  @override
  List<Object?> get props => [
        id,
        corporateName,
        document,
      ];
}
