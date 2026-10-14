// Project imports:
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/modules/clearance/data/models/clearance_model.dart';

abstract interface class ClearanceRemoteDataSource {
  Future<List<ClearanceModel>> getClearancesByOrderId({
    required num orderId,
  });
}

class ClearanceRemoteDataSourceImpl implements ClearanceRemoteDataSource {
  final RestClient restClient;

  ClearanceRemoteDataSourceImpl({required this.restClient});

  @override
  Future<List<ClearanceModel>> getClearancesByOrderId(
      {required num orderId}) async {
    final response = await restClient.get(
      '/clearances/$orderId',
    );

    return (response as List)
        .map(
          (e) => ClearanceModel.fromJson(json: e),
        )
        .toList();
  }
}
