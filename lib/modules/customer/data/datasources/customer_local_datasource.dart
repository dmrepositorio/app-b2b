// Dart imports:
import 'dart:convert';

// Project imports:
import 'package:app_jspecas/core/data/datasources/local_client.dart';
import 'package:app_jspecas/modules/customer/data/models/customer_model.dart';

abstract class CustomerLocalDataSource {
  CustomerModel? getCustomer();

  Future<bool> cacheCustomer({required CustomerModel customerToCache});

  bool checkCustomerSellerId({
    required num sellerId,
  });

  Future<bool> deleteCustomer();
}

class CustomerLocalDataSourceImpl implements CustomerLocalDataSource {
  final LocalClient localClient;

  CustomerLocalDataSourceImpl({required this.localClient});

  final String customerKey = 'CACHED_CUSTOMER';

  @override
  CustomerModel? getCustomer() {
    final json = localClient.getValue<String>(key: customerKey);

    return json != null
        ? CustomerModel.fromJson(
            json: jsonDecode(json),
          )
        : null;
  }

  @override
  Future<bool> cacheCustomer({required CustomerModel customerToCache}) async {
    final json = jsonEncode(customerToCache.toJson());

    return await localClient.setValue<String>(
      key: customerKey,
      value: json,
    );
  }

  @override
  bool checkCustomerSellerId({required num sellerId}) {
    final customer = getCustomer();

    return customer?.sellerId == sellerId.toInt();
  }

  @override
  Future<bool> deleteCustomer() async {
    return await localClient.deleteValue(key: customerKey);
  }
}
