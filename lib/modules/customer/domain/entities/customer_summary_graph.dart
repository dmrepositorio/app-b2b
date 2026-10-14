import 'package:equatable/equatable.dart';

class CustomerSummaryGraph extends Equatable {
  final double totalOverall;
  final double totalOverdue;
  final double totalDue;
  final double averageTerm;
  final double averageDelay;
  final int partnerCode;

  const CustomerSummaryGraph({
    required this.totalOverall,
    required this.totalOverdue,
    required this.totalDue,
    required this.averageTerm,
    required this.averageDelay,
    required this.partnerCode,
  });

  @override
  List<Object?> get props => [
        totalOverall,
        totalOverdue,
        totalDue,
        averageTerm,
        averageDelay,
        partnerCode,
      ];
}
