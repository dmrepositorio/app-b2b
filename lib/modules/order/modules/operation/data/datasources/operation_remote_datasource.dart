// Project imports:
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/modules/order/modules/operation/data/models/operation_model.dart';

abstract class OperationRemoteDataSource {
  Future<List<OperationModel>> getOperations();
}

class OperationRemoteDataSourceImpl implements OperationRemoteDataSource {
  final RestClient restClient;

  OperationRemoteDataSourceImpl({
    required this.restClient,
  });

  @override
  Future<List<OperationModel>> getOperations() async {
    final response = await restClient.get('/operation');

    final responseList = response as List;

    return responseList
        .map(
          (e) => OperationModel.fromJson(json: e),
        )
        .toList();
  }
}
