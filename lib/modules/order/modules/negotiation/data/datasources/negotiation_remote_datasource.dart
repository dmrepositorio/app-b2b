// Project imports:
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/data/models/negotiation_model.dart';

abstract class NegotiationRemoteDataSource {
  Future<List<NegotiationModel>> getNegotiations();
  Future<List<NegotiationModel>> getNegotiationsByOperationType(
      {required num operationTypeId});
}

class NegotiationRemoteDataSourceImpl implements NegotiationRemoteDataSource {
  final RestClient restClient;

  NegotiationRemoteDataSourceImpl({required this.restClient});

  @override
  Future<List<NegotiationModel>> getNegotiations() async {
    final response = await restClient.get('/negotiation/');

    final responseList = response as List;

    return responseList
        .map(
          (e) => NegotiationModel.fromJson(json: e),
        )
        .toList();
  }

  @override
  Future<List<NegotiationModel>> getNegotiationsByOperationType(
      {required num operationTypeId}) async {
    final response = await restClient.get('/negotiation/$operationTypeId');

    final responseList = response as List;

    return responseList
        .map(
          (e) => NegotiationModel.fromJson(json: e),
        )
        .toList();
  }
}
