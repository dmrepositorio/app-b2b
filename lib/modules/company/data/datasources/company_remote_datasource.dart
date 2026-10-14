// Project imports:
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/modules/company/data/models/company_model.dart';

abstract class CompanyRemoteDataSource {
  Future<List<CompanyModel>> getCompanies();
  Future<CompanyModel> getCompany({required String companyId});
}

class CompanyRemoteDataSourceImpl implements CompanyRemoteDataSource {
  final RestClient restClient;

  CompanyRemoteDataSourceImpl({required this.restClient});

  @override
  Future<List<CompanyModel>> getCompanies() async {
    final response = await restClient.get('/company');

    if (response is List) {
      return response.map((e) => CompanyModel.fromJson(json: e)).toList();
    }

    throw const ServerException(
        statusCode: 500,
        message: 'Erro ao buscar empresas',
        title: 'Erro ao buscar empresas');
  }

  @override
  Future<CompanyModel> getCompany({required String companyId}) async {
    final response = await restClient.get('/company/$companyId');

    return CompanyModel.fromJson(json: response);
  }
}
