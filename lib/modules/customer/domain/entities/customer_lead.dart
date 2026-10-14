// Package imports:
import 'package:equatable/equatable.dart';

class CustomerLead extends Equatable {
  final num id;
  final num customerId;
  final num userId;
  final DateTime createdAt;
  final String? socialNetwork;
  final String? socialNetworkType;
  final String? truckBrand;

  const CustomerLead({
    required this.id,
    required this.customerId,
    required this.userId,
    required this.createdAt,
    this.socialNetwork,
    this.socialNetworkType,
    this.truckBrand,
  });

  const CustomerLead.emptyId({
    required this.userId,
    required this.createdAt,
    this.socialNetwork,
    this.socialNetworkType,
    this.truckBrand,
    this.id = 0,
    this.customerId = 0,
  });

  @override
  List<Object?> get props => [
        id,
        customerId,
        userId,
        createdAt,
        socialNetwork,
        socialNetworkType,
        truckBrand
      ];
}
