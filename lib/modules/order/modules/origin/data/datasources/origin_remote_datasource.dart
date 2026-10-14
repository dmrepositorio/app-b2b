// Project imports:
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/modules/order/modules/origin/data/models/origin_model.dart';

abstract class OriginRemoteDataSource {
  Future<List<OriginModel>> getOrigins();
}

class OriginRemoteDataSourceImpl implements OriginRemoteDataSource {
  final RestClient restClient;

  OriginRemoteDataSourceImpl({required this.restClient});

  @override
  Future<List<OriginModel>> getOrigins() async {
    final response = await restClient.get('/nature');

    final responseList = response as List;

    return responseList.map((e) => OriginModel.fromJson(json: e)).toList();
  }
}
