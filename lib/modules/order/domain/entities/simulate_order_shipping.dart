// Package imports:
import 'package:app_jspecas/modules/shipping/data/models/shipping_company_model.dart';
import 'package:equatable/equatable.dart';

class SimulateOrderShipping extends Equatable {
  final num simulateId;
  final num? nunota;
  final ShippingCompanyModel companyShipping;
  final DateTime? departureDate;
  final DateTime? arrivalDate;
  final num price;
  final num? workingDays;
  final bool? isOwnShipping;

  const SimulateOrderShipping({
    required this.simulateId,
    this.nunota,
    required this.companyShipping,
    this.departureDate,
    this.arrivalDate,
    required this.price,
    this.workingDays,
    this.isOwnShipping = false,
  });

  @override
  List<Object?> get props => [
        simulateId,
        nunota,
        companyShipping,
        departureDate,
        arrivalDate,
        price,
        workingDays,
        isOwnShipping,
      ];
}
