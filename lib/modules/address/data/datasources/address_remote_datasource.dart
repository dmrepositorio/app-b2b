// Project imports:
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/modules/address/data/models/address_model.dart';
import 'package:app_jspecas/modules/address/data/models/city_model.dart';
import 'package:app_jspecas/modules/address/data/models/federal_unit_model.dart';
import 'package:app_jspecas/modules/address/data/models/neighborhood_model.dart';
import 'package:app_jspecas/modules/address/data/models/street_address_model.dart';
import 'package:app_jspecas/modules/address/data/models/street_adress_type_model.dart';
import 'package:app_jspecas/modules/address/domain/entities/address.dart';

abstract interface class AddressRemoteDatasource {
  Future<List<FederalUnitModel>> getFederalUnits();
  Future<List<StreetAddressTypeModel>> getStreetAddressTypes();
  Future<List<AddressModel>> getAddressByPostalCode({
    required String postalCode,
  });

  Future<List<StreetAddressModel>> searchStreetAddress({
    required String query,
  });
  Future<List<NeighborhoodModel>> searchNeighborhood({
    required String query,
  });
  Future<List<CityModel>> searchCity({
    required String query,
  });

  Future<StreetAddressModel> createStreetAddress({
    required String description,
    required String type,
  });

  Future<NeighborhoodModel> createNeighborhood({
    required String name,
  });

  Future<CityModel> createCity({
    required String name,
    required String federalUnitId,
  });
}

class AddressRemoteDatasourceImpl implements AddressRemoteDatasource {
  final RestClient restClient;

  AddressRemoteDatasourceImpl({
    required this.restClient,
  });

  @override
  Future<CityModel> createCity({
    required String name,
    required String federalUnitId,
  }) async {
    final payload = {
      'nome': name,
      'cod_uf': federalUnitId,
    };

    final response = await restClient.post(
      '/address/create-city',
      body: payload,
    );

    return CityModel.fromJson(json: response);
  }

  @override
  Future<NeighborhoodModel> createNeighborhood({
    required String name,
  }) async {
    final payload = {
      'nome': name,
    };

    final response = await restClient.post(
      '/address/create-neighborhood',
      body: payload,
    );

    return NeighborhoodModel.fromJson(json: response);
  }

  @override
  Future<StreetAddressModel> createStreetAddress({
    required String type,
    required String description,
  }) async {
    final payload = {
      'nome': description,
      'tipo': type,
    };

    final response = await restClient.post(
      '/address/create-address',
      body: payload,
    );

    return StreetAddressModel.fromJson(json: response);
  }

  @override
  Future<List<AddressModel>> getAddressByPostalCode({
    required String postalCode,
  }) async {
    final response = await restClient.get(
      '/address/$postalCode',
    );

    return (response as List)
        .map((e) => AddressModel.fromJson(json: e))
        .toList();
  }

  @override
  Future<List<FederalUnitModel>> getFederalUnits() async {
    final response = await restClient.get(
      '/address/uf',
    );

    return (response as List)
        .map((e) => FederalUnitModel.fromJson(json: e))
        .toList();
  }

  @override
  Future<List<StreetAddressTypeModel>> getStreetAddressTypes() async {
    final response = await restClient.get(
      '/address/address-type',
    );

    return (response as List)
        .map((e) => StreetAddressTypeModel.fromJson(json: e))
        .toList();
  }

  @override
  Future<List<CityModel>> searchCity({
    required String query,
  }) async {
    final queryParameters = {
      'name': query,
      'type': AddressItemType.city.name,
    };

    final response = await restClient.get(
      '/address/search',
      queryParameters: queryParameters,
    );

    return (response as List).map((e) => CityModel.fromJson(json: e)).toList();
  }

  @override
  Future<List<NeighborhoodModel>> searchNeighborhood({
    required String query,
  }) async {
    final queryParameters = {
      'name': query,
      'type': AddressItemType.neighborhood.name,
    };

    final response = await restClient.get(
      '/address/search',
      queryParameters: queryParameters,
    );

    return (response as List)
        .map((e) => NeighborhoodModel.fromJson(json: e))
        .toList();
  }

  @override
  Future<List<StreetAddressModel>> searchStreetAddress({
    required String query,
  }) async {
    final queryParameters = {
      'name': query,
      'type': AddressItemType.address.name,
    };

    final response = await restClient.get(
      '/address/search',
      queryParameters: queryParameters,
    );

    return (response as List)
        .map((e) => StreetAddressModel.fromJson(json: e))
        .toList();
  }
}
