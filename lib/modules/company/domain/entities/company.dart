// Package imports:
import 'package:equatable/equatable.dart';

class Company extends Equatable {
  final num id;
  final String fantasyName;
  final String corporateName;
  final String document;
  final num pricingTableId;
  final String? cepAddress;

  const Company({
    required this.id,
    required this.fantasyName,
    required this.corporateName,
    required this.document,
    required this.pricingTableId,
    this.cepAddress,
  });

  String get shortName => fantasyName.isNotEmpty
      ? fantasyName.split('JS PECAS - ').last
      : corporateName;

  @override
  List<Object?> get props => [
        id,
        fantasyName,
        corporateName,
        document,
        pricingTableId,
        cepAddress,
      ];
}
