// Project imports:
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/modules/shipping/data/models/shipping_company_model.dart';

abstract interface class ShippingCompanyRemoteDataSource {
  Future<List<ShippingCompanyModel>> getShippingCompanies(
      {required String searchTerm});
}

class ShippingCompanyRemoteDataSourceImpl
    implements ShippingCompanyRemoteDataSource {
  final RestClient restClient;

  ShippingCompanyRemoteDataSourceImpl({
    required this.restClient,
  });

  @override
  Future<List<ShippingCompanyModel>> getShippingCompanies(
      {required String searchTerm}) async {
    final response = await restClient.get(
      '/shipping/companies',
      queryParameters: {
        'search': searchTerm,
      },
    );

    final responseList = response as List;

    return responseList
        .map((e) =>
            ShippingCompanyModel.fromJson(json: e as Map<String, dynamic>))
        .toList();
  }
}
