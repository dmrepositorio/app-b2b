// Package imports:
import 'package:equatable/equatable.dart';

class PricingTable extends Equatable {
  final num id;
  final String number;
  final String? effectiveDate;
  final num? percentage;

  const PricingTable({
    required this.id,
    required this.number,
    this.effectiveDate,
    this.percentage,
  });

  @override
  List<Object?> get props => [
        id,
        number,
        effectiveDate,
        percentage,
      ];
}
