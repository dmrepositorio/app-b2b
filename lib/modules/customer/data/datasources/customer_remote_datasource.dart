// Package imports:
import 'package:app_jspecas/modules/customer/data/models/customer_debit_finance_model.dart';
import 'package:app_jspecas/modules/customer/data/models/customer_graph_indicator_model.dart';
import 'package:app_jspecas/modules/customer/data/models/customer_indicator_model.dart';
import 'package:intl/intl.dart';

// Project imports:
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/modules/customer/data/models/customer_lead_model.dart';
import 'package:app_jspecas/modules/customer/data/models/customer_model.dart';
import 'package:app_jspecas/modules/shipping/domain/entities/shipping_option.dart';

abstract class CustomerRemoteDataSource {
  Future<CustomerModel> getCustomer({
    required String customerDocument,
  });

  Future<List<CustomerModel>> getCustomers({
    required String searchTerm,
  });

  Future<CustomerModel> getCustomerByEmail({
    required String email,
  });

  Future<CustomerModel> createCustomer({
    required CustomerModel customer,
  });

  Future<CustomerLeadModel> createCustomerLead({
    required CustomerLeadModel customerLead,
  });

  Future<CustomerGroupIndicatorsModel> getCustomerIndicators({
    required String customerId,
  });

  Future<CustomerGraphIndicatorModel> getCustomerGraphIndicators({
    required String customerId,
  });

  Future<CustomerDebitFinanceModel> getCustomerHasDebitFinance({
    required String customerId,
  });
}

class CustomerRemoteDataSourceImpl implements CustomerRemoteDataSource {
  final RestClient restClient;

  CustomerRemoteDataSourceImpl({
    required this.restClient,
  });

  @override
  Future<CustomerModel> getCustomer({
    required String customerDocument,
  }) async {
    final queryParameters = {
      'search': customerDocument,
    };

    final response = await restClient.get(
      '/customers',
      queryParameters: queryParameters,
    );

    final responseList = response as List;

    return CustomerModel.fromJson(json: responseList.first);
  }

  @Deprecated('Use getCustomers instead')
  @override
  Future<List<CustomerModel>> getCustomers({
    required String searchTerm,
  }) async {
    final queryParameters = {
      'search': searchTerm,
    };
    final response = await restClient.get(
      '/customers',
      queryParameters: queryParameters,
    );

    final responseList = response as List;

    return responseList
        .map(
          (e) => CustomerModel.fromJson(json: e),
        )
        .toList();
  }

  @override
  Future<CustomerModel> createCustomer(
      {required CustomerModel customer}) async {
    final payload = {
      "id": customer.id,
      "document": customer.document,
      "email": customer.email,
      "name": customer.name,
      "phone": customer.phone,
      "person_type": customer.personType,
      "is_rural_producer": customer.isRuralProducer,
      "is_public_agency": customer.isPublicAgency,
      "postal_code": customer.address?.postalCode,
      "address_id": customer.address?.id,
      "neighborhood_id": customer.address?.neighborhoodId,
      "city_id": customer.address?.cityId,
      "address_number": customer.address?.number,
      "complement": customer.address?.complement,
      "seller_id": customer.sellerId,
    };

    final response = await restClient.post(
      '/customers/',
      body: payload,
    );

    return CustomerModel.fromJson(json: response);
  }

  // ignore: unused_element
  String _fobOrNot(ShippingOption? shippingOption) {
    switch (shippingOption?.value) {
      case 'F':
        return '1';
      default:
        return '0';
    }
  }

  @override
  Future<CustomerLeadModel> createCustomerLead(
      {required CustomerLeadModel customerLead}) async {
    final payload = {
      "customer_id": customerLead.customerId,
      "user_id": customerLead.userId,
      "social_network": customerLead.socialNetwork,
      "social_network_type": customerLead.socialNetworkType,
      "truck_brand": customerLead.truckBrand,
      "created_at":
          DateFormat('dd/MM/yyyy HH:mm:ss').format(customerLead.createdAt),
    };

    final response = await restClient.post(
      '/customers/lead',
      body: payload,
    );

    return CustomerLeadModel.fromJson(json: response);
  }

  @override
  Future<CustomerModel> getCustomerByEmail({required String email}) async {
    final queryParameters = {
      'email': email,
    };

    final response = await restClient.get(
      '/customers/email',
      queryParameters: queryParameters,
    );

    return CustomerModel.fromJson(json: response);
  }

  @override
  Future<CustomerGroupIndicatorsModel> getCustomerIndicators({
    required String customerId,
  }) async {
    final response = await restClient.get(
      '/customers/indicators/$customerId',
    );

    return CustomerGroupIndicatorsModel.fromJson(response);
  }

  @override
  Future<CustomerGraphIndicatorModel> getCustomerGraphIndicators({
    required String customerId,
  }) async {
    final response = await restClient.get(
      '/customers/debts/$customerId',
    );

    return CustomerGraphIndicatorModel.fromJson(response);
  }

  @override
  Future<CustomerDebitFinanceModel> getCustomerHasDebitFinance({
    required String customerId,
  }) async {
    final response = await restClient.get(
      '/customers/debts/flag/$customerId',
    );

    return CustomerDebitFinanceModel.fromJson(response);
  }
}
