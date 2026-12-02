// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/auth/domain/entities/user.dart';
import 'package:app_jspecas/modules/auth/domain/repositories/auth_repository.dart';
import 'package:app_jspecas/modules/auth/domain/usecases/get_user.dart';
import 'package:app_jspecas/modules/customer/data/datasources/customer_local_datasource.dart';
import 'package:app_jspecas/modules/customer/data/datasources/customer_remote_datasource.dart';
import 'package:app_jspecas/modules/customer/data/models/customer_model.dart';
import 'package:app_jspecas/modules/customer/data/repositories/customer_repository_impl.dart';
import 'package:app_jspecas/modules/customer/domain/usecases/delete_customer.dart';
import 'package:app_jspecas/modules/customer/domain/usecases/retrieve_customer.dart';
import 'package:app_jspecas/modules/customer/domain/usecases/save_customer.dart';
import 'package:app_jspecas/modules/customer/domain/usecases/search_customer.dart';
import 'package:app_jspecas/modules/customer/domain/usecases/search_customers.dart';
import 'package:app_jspecas/modules/customer/presentation/bloc/customer_selector/customer_selector_cubit.dart';
import 'package:app_jspecas/modules/customer/presentation/bloc/customer_selector/customer_selector_states.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_selector/customer_search.dart';
import 'package:app_jspecas/modules/princing_table/domain/repositories/pricing_table_repository.dart';
import 'package:app_jspecas/modules/princing_table/domain/usecases/delete_pricing_table.dart';
import 'package:app_jspecas/modules/princing_table/domain/usecases/get_pricing_table.dart';
import 'package:app_jspecas/modules/princing_table/domain/usecases/save_pricing_table.dart';
import 'package:app_jspecas/modules/shipping/domain/repositories/shipping_option_repository.dart';
import 'package:app_jspecas/modules/shipping/domain/usecases/shipping_option/delete_shipping_option.dart';
import 'package:app_jspecas/modules/shipping/domain/usecases/shipping_option/get_shipping_options.dart';
import 'package:app_jspecas/modules/shipping/domain/usecases/shipping_option/retrieve_shipping_option.dart';
import 'package:app_jspecas/modules/shipping/domain/usecases/shipping_option/save_shipping_option.dart';

class _StubRestClient implements RestClient {
  final List<Map<String, dynamic>> requests = [];
  final Map<String, List<Map<String, dynamic>>> responsesBySearch;

  _StubRestClient({required this.responsesBySearch});

  @override
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
  }) async {
    requests.add({
      'path': path,
      'queryParameters': queryParameters,
    });
    final search = queryParameters?['search']?.toString() ?? '';
    final result = responsesBySearch[search];
    if (result == null) {
      throw const ServerException(
        statusCode: 404,
        title: 'Erro',
        message: 'Cliente não encontrado',
      );
    }
    return result;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _StubCustomerLocalDataSource implements CustomerLocalDataSource {
  @override
  Future<bool> cacheCustomer({required CustomerModel customerToCache}) async =>
      true;

  @override
  bool checkCustomerSellerId({required num sellerId}) => true;

  @override
  Future<bool> deleteCustomer() async => true;

  @override
  CustomerModel? getCustomer() => null;
}

class _StubAuthRepository implements AuthRepository {
  @override
  Either<Failure, User?> getUser() => const Right(null);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _StubShippingOptionRepository implements ShippingOptionRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _StubPricingTableRepository implements PricingTableRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

Map<String, dynamic> _customerPayload({
  required int id,
  required String name,
  required String document,
}) =>
    {
      'codparc': id,
      'nomeparc': name,
      'cgc_cpf': document,
      'cliente': true,
      'ativo': true,
      'fornecedor': false,
      'tippessoa': 'J',
    };

CustomerSelectorCubit _buildCubit(RestClient restClient) {
  final customerRepo = CustomerRepositoryImpl(
    localDataSource: _StubCustomerLocalDataSource(),
    remoteDataSource: CustomerRemoteDataSourceImpl(restClient: restClient),
  );
  final shippingRepo = _StubShippingOptionRepository();
  final pricingRepo = _StubPricingTableRepository();
  final authRepo = _StubAuthRepository();

  return CustomerSelectorCubit(
    searchCustomer: SearchCustomer(repository: customerRepo),
    searchCustomers: SearchCustomers(repository: customerRepo),
    retrieveCustomer: RetrieveCustomer(repository: customerRepo),
    deleteCustomer: DeleteCustomer(repository: customerRepo),
    saveCustomer: SaveCustomer(repository: customerRepo),
    getShippingOptions: GetShippingOptions(repository: shippingRepo),
    saveShippingOption: SaveShippingOption(repository: shippingRepo),
    retrieveShippingOption: RetrieveShippingOption(repository: shippingRepo),
    deleteShippingOption: DeleteShippingOption(repository: shippingRepo),
    getPricingTable: GetPricingTable(repository: pricingRepo),
    savePricingTable: SavePricingTable(repository: pricingRepo),
    deletePricingTable: DeletePricingTable(repository: pricingRepo),
    getUser: GetUser(repository: authRepo),
    customerDocumentController: TextEditingController(),
    formKey: GlobalKey<FormState>(),
  );
}

Widget _wrapWithRouter(CustomerSelectorCubit cubit) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, __) => Scaffold(
          body: BlocProvider<CustomerSelectorCubit>.value(
            value: cubit,
            child: const SingleChildScrollView(child: CustomerSearch()),
          ),
        ),
      ),
    ],
  );
  return MaterialApp.router(routerConfig: router);
}

void main() {
  testWidgets(
      'CustomerSearch exibe dica com cidade, envia search para /customers e trata 404 como lista vazia',
      (tester) async {
    final restClient = _StubRestClient(
      responsesBySearch: {
        'Anápolis': [
          _customerPayload(
            id: 101,
            name: 'Auto Pecas Anapolis',
            document: '00194945000191',
          ),
        ],
        '00194945000191': [
          _customerPayload(
            id: 101,
            name: 'Auto Pecas Anapolis',
            document: '00194945000191',
          ),
        ],
      },
    );
    final cubit = _buildCubit(restClient);
    addTearDown(cubit.close);

    final emitted = <CustomerSelectorState>[];
    final sub = cubit.stream.listen(emitted.add);
    addTearDown(sub.cancel);

    await tester.pumpWidget(_wrapWithRouter(cubit));
    await tester.pumpAndSettle();

    // Critério 1: dica do campo menciona cidade.
    expect(
      find.text('Nome/Razão Social, CPF/CNPJ ou cidade'),
      findsOneWidget,
    );

    // Busca por cidade usa o mesmo parâmetro `search` em GET /customers.
    await tester.enterText(find.byType(TextFormField), 'Anápolis');
    await tester.pump(const Duration(milliseconds: 550));
    await tester.pumpAndSettle();

    expect(restClient.requests.last['path'], '/customers');
    expect(restClient.requests.last['queryParameters'], {'search': 'Anápolis'});
    expect(find.text('101 - Auto Pecas Anapolis'), findsOneWidget);

    // Busca por documento continua funcionando igual.
    await tester.enterText(find.byType(TextFormField), '00194945000191');
    await tester.pump(const Duration(milliseconds: 550));
    await tester.pumpAndSettle();

    expect(restClient.requests.last['path'], '/customers');
    expect(
      restClient.requests.last['queryParameters'],
      {'search': '00194945000191'},
    );
    expect(find.text('101 - Auto Pecas Anapolis'), findsOneWidget);

    // Cidade sem cliente (404): limpa resultado anterior e exibe estado vazio sem erro.
    await tester.enterText(find.byType(TextFormField), 'Cidade Sem Cliente');
    await tester.pump(const Duration(milliseconds: 550));
    await tester.pumpAndSettle();

    expect(restClient.requests.last['path'], '/customers');
    expect(
      restClient.requests.last['queryParameters'],
      {'search': 'Cidade Sem Cliente'},
    );
    expect(find.text('101 - Auto Pecas Anapolis'), findsNothing);
    expect(find.text('Nenhum cliente encontrado.'), findsOneWidget);
    expect(emitted.whereType<CustomerSelectorError>(), isEmpty);
  });
}
