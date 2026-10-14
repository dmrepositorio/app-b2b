import 'package:app_jspecas/modules/customer/domain/entities/customer_finances_graph_data.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer_summary_graph.dart';
import 'package:equatable/equatable.dart';

class CustomerGraphIndicator extends Equatable {
  final List<CustomerFinancesGraphData>? customerFinancesGraphData;
  final CustomerSummaryGraph? customerSummaryGraph;

  const CustomerGraphIndicator({
    required this.customerFinancesGraphData,
    required this.customerSummaryGraph,
  });

  bool get hasValidGraph =>
      (customerFinancesGraphData != null &&
          customerFinancesGraphData!.isNotEmpty) &&
      customerSummaryGraph != null;

  @override
  List<Object?> get props => [
        customerFinancesGraphData,
        customerSummaryGraph,
      ];
}
