// Dart imports:
import 'dart:convert';

// Project imports:
import 'package:app_jspecas/core/data/datasources/local_client.dart';
import 'package:app_jspecas/modules/company/data/models/company_model.dart';

abstract class CompanyLocalDataSource {
  CompanyModel? getCompany();
  Future<bool> saveCompany({required CompanyModel company});
  Future<bool> deleteCompany();
}

class CompanyLocalDataSourceImpl implements CompanyLocalDataSource {
  final LocalClient localClient;

  CompanyLocalDataSourceImpl({required this.localClient});

  final String _companyKey = 'CACHED_COMPANY';

  @override
  CompanyModel? getCompany() {
    final companyJson = localClient.getValue<String>(key: _companyKey);
    return companyJson != null
        ? CompanyModel.fromJson(
            json: jsonDecode(companyJson),
          )
        : null;
  }

  @override
  Future<bool> saveCompany({required CompanyModel company}) {
    return localClient.setValue<String>(
      key: _companyKey,
      value: jsonEncode(company.toJson()),
    );
  }

  @override
  Future<bool> deleteCompany() async {
    return localClient.deleteValue(key: _companyKey);
  }
}
