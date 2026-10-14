// Dart imports:
import 'dart:convert';

// Project imports:
import 'package:app_jspecas/core/data/datasources/local_client.dart';
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/modules/region/data/models/region_model.dart';

abstract class LocalRegionDataSource {
  List<RegionModel> getRegions();
  RegionModel getRegion();
  Future<bool> cacheRegions({required List<RegionModel> regionsToCache});
  Future<bool> cacheRegion({required RegionModel regionToCache});
}

class LocalRegionDataSourceImpl implements LocalRegionDataSource {
  final LocalClient localClient;

  LocalRegionDataSourceImpl({required this.localClient});

  final String regionsKey = 'CACHED_REGIONS';
  final String regionKey = 'CACHED_REGION';

  @override
  Future<bool> cacheRegion({required RegionModel regionToCache}) {
    final json = jsonEncode(regionToCache.toJson());

    return localClient.setValue<String>(
      key: regionKey,
      value: json,
    );
  }

  @override
  Future<bool> cacheRegions({required List<RegionModel> regionsToCache}) {
    final json = jsonEncode(
      regionsToCache.map((region) => region.toJson()).toList(),
    );

    return localClient.setValue<String>(
      key: regionsKey,
      value: json,
    );
  }

  @override
  RegionModel getRegion() {
    final json = localClient.getValue<String>(key: regionKey);

    if (json != null) {
      return RegionModel.fromJson(json: jsonDecode(json));
    } else {
      throw const CacheException(
        title: 'Erro local',
        message: 'Erro ao obter região',
      );
    }
  }

  @override
  List<RegionModel> getRegions() {
    final json = localClient.getValue<String>(key: regionsKey);

    if (json != null) {
      final List<dynamic> regionsJson = jsonDecode(json);

      return regionsJson
          .map(
            (regionJson) => RegionModel.fromJson(
              json: regionJson,
            ),
          )
          .toList();
    } else {
      throw const CacheException(
        title: 'Erro local',
        message: 'Erro ao obter regiões',
      );
    }
  }
}
