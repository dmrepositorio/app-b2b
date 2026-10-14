// Project imports:
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/modules/brand/data/models/brand_model.dart';

abstract class BrandRemoteDataSource {
  Future<BrandModel> getBrand(String brandId);
}

class BrandRemoteDataSourceImpl implements BrandRemoteDataSource {
  final RestClient restClient;

  BrandRemoteDataSourceImpl({required this.restClient});

  @override
  Future<BrandModel> getBrand(String brandId) async {
    final response = await restClient.get('/brand/$brandId');

    return BrandModel.fromJson(json: response);
  }
}
