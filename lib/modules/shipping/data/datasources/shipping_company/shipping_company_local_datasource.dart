// Dart imports:
import 'dart:convert';

// Project imports:
import 'package:app_jspecas/core/data/datasources/local_client.dart';
import 'package:app_jspecas/modules/shipping/data/models/shipping_company_model.dart';

abstract interface class ShippingCompanyLocalDataSource {
  Future<bool> saveShippingCompany(
      {required ShippingCompanyModel shippingCompany});
  ShippingCompanyModel? retrieveShippingCompany();
}

class ShippingCompanyLocalDataSourceImpl
    implements ShippingCompanyLocalDataSource {
  final LocalClient localClient;

  ShippingCompanyLocalDataSourceImpl({
    required this.localClient,
  });

  final String _shippingCompanyKey = 'CACHED_SHIPPING_COMPANY';

  @override
  ShippingCompanyModel? retrieveShippingCompany() {
    final shippingCompany =
        localClient.getValue<String>(key: _shippingCompanyKey);

    if (shippingCompany != null) {
      return ShippingCompanyModel.fromJson(json: jsonDecode(shippingCompany));
    }

    return null;
  }

  @override
  Future<bool> saveShippingCompany(
      {required ShippingCompanyModel shippingCompany}) async {
    return localClient.setValue<String>(
      key: _shippingCompanyKey,
      value: jsonEncode(
        shippingCompany.toJson(),
      ),
    );
  }
}
