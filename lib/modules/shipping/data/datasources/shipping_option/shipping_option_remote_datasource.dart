// Project imports:
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/modules/shipping/data/models/shipping_option_model.dart';

abstract class ShippingOptionRemoteDataSource {
  Future<List<ShippingOptionModel>> getShippingOptions();
}

class ShippingOptionRemoteDataSourceImpl
    implements ShippingOptionRemoteDataSource {
  final RestClient restClient;

  ShippingOptionRemoteDataSourceImpl({
    required this.restClient,
  });

  @override
  Future<List<ShippingOptionModel>> getShippingOptions() async {
    final response = await restClient.get(
      '/shipping/options',
    );

    final responseList = response as List;

    return responseList
        .map((e) =>
            ShippingOptionModel.fromJson(json: e as Map<String, dynamic>))
        .toList();
  }
}
