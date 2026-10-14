import 'package:equatable/equatable.dart';

class Seller extends Equatable {
  final num id;
  final String name;
  final num companyId;
  final bool active;
  final num? customerId;
  final num? regionId;
  final num? functionId;
  final String? email;

  const Seller({
    required this.id,
    required this.name,
    required this.companyId,
    required this.active,
    this.customerId,
    this.regionId,
    this.functionId,
    this.email,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        companyId,
        active,
        customerId,
        regionId,
        functionId,
        email,
      ];
}
