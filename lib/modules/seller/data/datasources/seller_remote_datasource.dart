import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/modules/seller/data/models/seller_model.dart';

abstract interface class SellerRemoteDatasource {
  Future<List<SellerModel>> getSellersByCompany({
    required String companyId,
  });
}

class SellerRemoteDatasourceImpl implements SellerRemoteDatasource {
  final RestClient restClient;

  SellerRemoteDatasourceImpl({
    required this.restClient,
  });

  @override
  Future<List<SellerModel>> getSellersByCompany({
    required String companyId,
  }) async {
    final queryParameters = {
      'codemp': companyId,
    };

    final response = await restClient.get(
      '/seller/by-company',
      queryParameters: queryParameters,
    );

    final responseList = response as List;

    return responseList.map((e) => SellerModel.fromJson(json: e)).toList();
  }
}
