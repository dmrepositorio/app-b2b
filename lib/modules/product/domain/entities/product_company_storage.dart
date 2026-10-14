// Package imports:
import 'package:equatable/equatable.dart';

class ProductCompanyStorage extends Equatable {
  final num locationId;
  final num reserved;
  final num available;
  final String locationDescription;
  final String authority;
  final String type;

  final num companyId;
  final String companyFantasyName;
  final DateTime updatedAt;
  final num quantity;

  const ProductCompanyStorage({
    required this.available,
    required this.reserved,
    required this.quantity,
    required this.updatedAt,
    required this.companyId,
    required this.companyFantasyName,
    required this.locationId,
    required this.locationDescription,
    required this.type,
    required this.authority,
  });

  String get shortCompanyName => companyFantasyName.split('JS PECAS - ').last;

  @override
  List<Object?> get props => [
        available,
        reserved,
        quantity,
        updatedAt,
        companyId,
        companyFantasyName,
        locationId,
        locationDescription,
        type,
        authority,
      ];
}
