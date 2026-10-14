import 'package:app_jspecas/modules/vehicle/data/models/model_detail_model.dart';
import 'package:app_jspecas/modules/vehicle/data/models/vehicle_brand_model.dart';
import 'package:app_jspecas/modules/vehicle/data/models/vehicle_line_model.dart';
import 'package:app_jspecas/modules/vehicle/data/models/vehicle_name_model.dart';
import 'package:app_jspecas/core/data/datasources/rest_client.dart';

abstract interface class VehicleRemoteDatasource {
  Future<List<VehicleLineModel>> getVehicleLines();

  Future<List<VehicleBrandModel>> getVehicleBrands({
    required int lineId,
  });

  Future<List<VehicleNameModel>> getVehicleNames({
    required int brandId,
  });

  Future<List<ModelDetailModel>> getVehicleModels({
    required int brandId,
    required String name,
  });

  Future<List<int>> getVehicleYears({
    required int brandId,
    required String name,
    required String model,
    required String engine,
    required String configuration,
  });
}

class VehicleRemoteDatasourceImpl implements VehicleRemoteDatasource {
  final RestClient restClient;

  VehicleRemoteDatasourceImpl({required this.restClient});

  @override
  Future<List<VehicleLineModel>> getVehicleLines() async {
    final response = await restClient.get(
      '/vehicle/lines',
    );

    if (response is List) {
      return response.map((e) => VehicleLineModel.fromJson(json: e)).toList();
    }

    return [];
  }

  @override
  Future<List<VehicleBrandModel>> getVehicleBrands({
    required int lineId,
  }) async {
    final response = await restClient.get(
      '/vehicle/brands',
      queryParameters: {
        'line': lineId,
      },
    );

    if (response is List) {
      return response.map((e) => VehicleBrandModel.fromJson(json: e)).toList();
    }

    return [];
  }

  @override
  Future<List<VehicleNameModel>> getVehicleNames({
    required int brandId,
  }) async {
    final response = await restClient.get(
      '/vehicle/names',
      queryParameters: {
        'brand': brandId,
      },
    );

    if (response is List) {
      return response.map((e) => VehicleNameModel.fromJson(json: e)).toList();
    }

    return [];
  }

  @override
  Future<List<ModelDetailModel>> getVehicleModels({
    required int brandId,
    required String name,
  }) async {
    final response = await restClient.get(
      '/vehicle/models',
      queryParameters: {
        'brand': brandId,
        'name': name,
      },
    );

    if (response is List) {
      return response.map((e) => ModelDetailModel.fromJson(json: e)).toList();
    }

    return [];
  }

  @override
  Future<List<int>> getVehicleYears({
    required int brandId,
    required String name,
    required String model,
    required String engine,
    required String configuration,
  }) async {
    final response = await restClient.get(
      '/vehicle/years',
      queryParameters: {
        'brand_id': brandId,
        'name': name,
        'model': model,
        'engine': engine,
        'configuration': configuration,
      },
    );

    if (response is List) {
      return response.map((e) => e as int).toList();
    }

    return [];
  }
}
