import 'package:app_jspecas/modules/customer/domain/entities/customer_summary_graph.dart';

class CustomerSummaryGraphModel extends CustomerSummaryGraph {
  const CustomerSummaryGraphModel({
    required super.totalOverall,
    required super.totalOverdue,
    required super.totalDue,
    required super.averageTerm,
    required super.averageDelay,
    required super.partnerCode,
  });

  factory CustomerSummaryGraphModel.fromJson(Map<String, dynamic> json) {
    return CustomerSummaryGraphModel(
      totalOverall: (json['totalgeral'] as num).toDouble(),
      totalOverdue: (json['totalatrasado'] as num).toDouble(),
      totalDue: (json['totalavencer'] as num).toDouble(),
      averageTerm: (json['prazomedio'] as num).toDouble(),
      averageDelay: (json['atrasomedio'] as num).toDouble(),
      partnerCode: json['codparc'],
    );
  }

  factory CustomerSummaryGraphModel.fromEntity(CustomerSummaryGraph entity) {
    return CustomerSummaryGraphModel(
      totalOverall: entity.totalOverall,
      totalOverdue: entity.totalOverdue,
      totalDue: entity.totalDue,
      averageTerm: entity.averageTerm,
      averageDelay: entity.averageDelay,
      partnerCode: entity.partnerCode,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalgeral': totalOverall,
      'totalatrasado': totalOverdue,
      'totalavencer': totalDue,
      'prazomedio': averageTerm,
      'atrasomedio': averageDelay,
      'codparc': partnerCode,
    };
  }
}
