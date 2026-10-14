// Project imports:
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/modules/shipping/data/models/shipping_type_model.dart';

abstract interface class ShippingTypeRemoteDataSource {
  Future<List<ShippingTypeModel>> getShippingTypes();
}

class ShippingTypeRemoteDataSourceImpl implements ShippingTypeRemoteDataSource {
  final RestClient restClient;

  ShippingTypeRemoteDataSourceImpl({
    required this.restClient,
  });

  @override
  Future<List<ShippingTypeModel>> getShippingTypes() async {
    final response = await restClient.get(
      '/shipping/types',
    );

    final responseList = response as List;

    return responseList
        .map(
          (e) => ShippingTypeModel.fromJson(json: e),
        )
        .toList();
  }
}
