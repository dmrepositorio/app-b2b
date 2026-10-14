// Project imports:
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/modules/princing_table/data/models/pricing_table_model.dart';

abstract class RemotePricingTableDataSource {
  Future<PricingTableModel> getPricingTable({required num id});
}

class RemotePricingTableDataSourceImpl implements RemotePricingTableDataSource {
  final RestClient restClient;

  RemotePricingTableDataSourceImpl({
    required this.restClient,
  });

  @override
  Future<PricingTableModel> getPricingTable({required num id}) async {
    final response = await restClient.get(
      '/tables/price/$id',
    );

    return PricingTableModel.fromJson(json: response);
  }
}
