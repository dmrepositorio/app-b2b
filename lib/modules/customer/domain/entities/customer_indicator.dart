import 'package:equatable/equatable.dart';

class CustomerGroupIndicators extends Equatable {
  final List<CustomerIndicator> limits;
  final List<CustomerIndicator> indicators;
  final List<CustomerIndicator> paymentOptions;

  const CustomerGroupIndicators({
    required this.limits,
    required this.indicators,
    required this.paymentOptions,
  });

  @override
  List<Object?> get props => [
        limits,
        indicators,
        paymentOptions,
      ];
}

class CustomerIndicator extends Equatable {
  final String indicator;
  final dynamic value;
  final num codparc;

  const CustomerIndicator({
    required this.indicator,
    required this.value,
    required this.codparc,
  });

  @override
  List<Object?> get props => [
        indicator,
        value,
        codparc,
      ];
}
