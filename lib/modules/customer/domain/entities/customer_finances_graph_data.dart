import 'package:equatable/equatable.dart';

class CustomerFinancesGraphData extends Equatable {
  final String indicator;
  final double value;
  final String type;
  final num partnerCode;

  const CustomerFinancesGraphData({
    required this.indicator,
    required this.value,
    required this.type,
    required this.partnerCode,
  });

  @override
  List<Object?> get props => [
        indicator,
        value,
        type,
        partnerCode,
      ];
}
