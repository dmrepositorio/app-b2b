// Project imports:
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/modules/region/data/models/region_model.dart';

abstract class RemoteRegionDataSource {
  Future<List<RegionModel>> getRegions();
}

class RemoteRegionDataSourceImpl implements RemoteRegionDataSource {
  final RestClient restClient;

  RemoteRegionDataSourceImpl({
    required this.restClient,
  });

  @override
  Future<List<RegionModel>> getRegions() async {
    final response = await restClient.get(
      '/regions',
    );

    final responseList = response as List;

    return responseList.map((e) => RegionModel.fromJson(json: e)).toList();
  }
}
