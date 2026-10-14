import 'package:app_jspecas/modules/customer/data/models/customer_finances_graph_data_model.dart';
import 'package:app_jspecas/modules/customer/data/models/customer_summary_graph_model.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer_graph_indicator.dart';

class CustomerGraphIndicatorModel extends CustomerGraphIndicator {
  const CustomerGraphIndicatorModel({
    required super.customerFinancesGraphData,
    required super.customerSummaryGraph,
  });

  factory CustomerGraphIndicatorModel.fromJson(Map<String, dynamic> json) {
    return CustomerGraphIndicatorModel(
      customerFinancesGraphData: json['graph'] != null
          ? (json['graph'] as List).map(
              (e) {
                return CustomerFinancesGraphDataModel.fromJson(e);
              },
            ).toList()
          : [],
      customerSummaryGraph: json['geral'] != null
          ? CustomerSummaryGraphModel.fromJson(json['geral'])
          : null,
    );
  }

  factory CustomerGraphIndicatorModel.fromEntity(
      CustomerGraphIndicator entity) {
    return CustomerGraphIndicatorModel(
      customerFinancesGraphData: entity.customerFinancesGraphData,
      customerSummaryGraph: entity.customerSummaryGraph,
    );
  }
}
