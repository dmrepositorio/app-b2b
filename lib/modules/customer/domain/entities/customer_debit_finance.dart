import 'package:equatable/equatable.dart';

class CustomerDebitFinance extends Equatable {
  final bool hasDebitFinance;

  const CustomerDebitFinance({
    required this.hasDebitFinance,
  });

  @override
  List<Object?> get props => [
        hasDebitFinance,
      ];
}
