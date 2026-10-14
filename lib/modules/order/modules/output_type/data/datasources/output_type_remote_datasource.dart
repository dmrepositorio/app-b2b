// Project imports:
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/modules/order/modules/output_type/data/models/output_type_model.dart';

abstract interface class OutputTypeRemoteDatasource {
  Future<List<OutputTypeModel>> getOutputTypes();
}

class OutputTypeRemoteDatasourceImpl implements OutputTypeRemoteDatasource {
  final RestClient restClient;

  OutputTypeRemoteDatasourceImpl({
    required this.restClient,
  });

  @override
  Future<List<OutputTypeModel>> getOutputTypes() async {
    final response = await restClient.get(
      '/shipping/output-types',
    );

    final responseList = response as List;

    return responseList.map((e) => OutputTypeModel.fromJson(json: e)).toList();
  }
}
