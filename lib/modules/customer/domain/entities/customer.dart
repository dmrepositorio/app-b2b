// Package imports:
import 'package:equatable/equatable.dart';

// Project imports:
import 'package:app_jspecas/modules/customer/domain/entities/customer_address.dart';

enum PersonType { physical, legal }

extension PersonTypeExtension on PersonType {
  String get value => this == PersonType.physical ? 'F' : 'J';
}

class Customer extends Equatable {
  final num id;
  final String name;
  final String? document;
  final bool isCustomer;
  final bool active;
  final num? pricingTableId;
  final bool? isSupplier;
  final String? personType;
  final String? icmsClassification;
  final String? email;
  final String? phone;
  final num? regionId;
  final num? sellerId;
  final String? corporateName;
  final bool? isRuralProducer;
  final bool? isPublicAgency;
  final CustomerAddress? address;

  const Customer({
    required this.id,
    required this.name,
    required this.document,
    required this.isCustomer,
    required this.active,
    this.pricingTableId,
    this.isSupplier,
    this.personType,
    this.icmsClassification,
    this.email,
    this.phone,
    this.regionId,
    this.sellerId,
    this.corporateName,
    this.isRuralProducer,
    this.isPublicAgency,
    this.address,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        document,
        isCustomer,
        active,
        isSupplier,
        personType,
        icmsClassification,
        email,
        phone,
        pricingTableId,
        regionId,
        sellerId,
        corporateName,
        isRuralProducer,
        isPublicAgency,
        address,
      ];
}
