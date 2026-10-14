// Package imports:

import 'dart:convert';
import 'dart:developer';

import 'package:app_jspecas/core/firebase/domain/usecases/remote_config.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer_debit_finance.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/order/data/models/order_header_model.dart';
import 'package:app_jspecas/modules/order/domain/usecases/save_filters_orders.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/presentation/bloc/negotiation_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_state.dart';
import 'package:flutter/widgets.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/auth/domain/entities/user.dart';
import 'package:app_jspecas/modules/auth/domain/usecases/get_user.dart';
import 'package:app_jspecas/modules/company/domain/entities/company.dart';
import 'package:app_jspecas/modules/company/domain/usecases/get_companies.dart';
import 'package:app_jspecas/modules/company/domain/usecases/retrieve_company.dart';
import 'package:app_jspecas/modules/company/presentation/bloc/company_selector_cubit.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer.dart';
import 'package:app_jspecas/modules/customer/domain/usecases/retrieve_customer.dart';
import 'package:app_jspecas/modules/order/domain/entities/active_order.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_header.dart';
import 'package:app_jspecas/modules/order/domain/usecases/save_active_order.dart';
import 'package:app_jspecas/modules/order/domain/usecases/upsert_order_header.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/domain/entities/negotiation.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/domain/usecases/get_negotiations_by_operation_type.dart';
import 'package:app_jspecas/modules/order/modules/operation/domain/entities/operation.dart';
import 'package:app_jspecas/modules/order/modules/operation/domain/usecases/get_operations.dart';
import 'package:app_jspecas/modules/order/modules/origin/domain/entities/origin.dart';
import 'package:app_jspecas/modules/order/modules/output_type/domain/entities/output_type.dart';
import 'package:app_jspecas/modules/order/modules/output_type/domain/usecases/get_output_types.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_header/order_header_state.dart';
import 'package:app_jspecas/modules/result_center/domain/entities/result_center.dart';

class OrderHeaderCubit extends Cubit<OrderHeaderState> {
  late final UpsertOrderHeader _upsertOrderHeader;
  late final RetrieveCustomer _retrieveCustomer;
  late final GetCompanies _getCompanies;
  late final GetOperations _getOperations;
  late final GetOutputTypes _getOutputTypes;
  late final GetNegotiationsByOperationType _getNegotiationsByOperationType;
  late final SaveActiveOrder _saveActiveOrder;

  late final GetUser _getUser;
  late final RetrieveCompany _retrieveCompany;

  late final RemoteConfig _remoteConfig;

  OrderHeader? _orderHeader;
  bool _showMoreFields = false;

  final List<Company> _companies = [];
  final List<Operation> _operations = [];
  final List<OutputType> _outputTypes = [];
  final List<Negotiation> _negotiations = [];
  final List<Negotiation> _filteredNegotiations = [];
  CustomerDebitFinance? _hasDebitFinance;
  CustomerDebitFinance? get hasDebitFinance => _hasDebitFinance;

  late final GlobalKey<FormState> _formKey;
  late final TextEditingController _negotiationSearchController;

  final num _defaultOperationId = 900;
  final String _defaultOutputTypeValue = 'Retirada';
  final num _defaultNegotiationId = 11;
  final Origin _defaultOrigin = const Origin(
    id: 1010101,
    description: 'DUPLICATAS',
    active: true,
  );

  final OrderHeader _defaultB2BOrderHeader = OrderHeader(
    outputType: const OutputType(
      name: 'Retirada',
      value: 'Retirada',
    ),
    negotiation: const Negotiation(
      negotiationId: 128,
      description: 'PIX',
      subNegotiationId: 1,
      subNegotiationDescription: 'A vista',
    ),
    operation: const Operation(
      id: 1018,
      description: 'PEDIDO DE VENDA DIGITAL',
      date: '2025-03-28 15:03:41',
      active: true,
    ),
    origin: const Origin(
      id: 1010101,
      description: 'DUPLICATAS',
      active: true,
    ),
    isPendingOrder: false,
  );

  OrderHeaderCubit({
    required UpsertOrderHeader upsertOrderHeader,
    required RetrieveCustomer retrieveCustomer,
    required GetCompanies getCompanies,
    required GetOperations getOperations,
    required GetOutputTypes getOutputTypes,
    required GetNegotiationsByOperationType getNegotiationsByOperationType,
    required GetUser getUser,
    required RetrieveCompany retrieveCompany,
    required GlobalKey<FormState> formKey,
    required TextEditingController negotiationSearchController,
    required SaveActiveOrder saveActiveOrder,
    required SaveFilters saveFilters,
    required RemoteConfig remoteConfig,
  }) : super(OrderHeaderInitial()) {
    _upsertOrderHeader = upsertOrderHeader;
    _retrieveCustomer = retrieveCustomer;
    _getCompanies = getCompanies;
    _getOperations = getOperations;
    _getOutputTypes = getOutputTypes;
    _getNegotiationsByOperationType = getNegotiationsByOperationType;
    _getUser = getUser;
    _retrieveCompany = retrieveCompany;
    _formKey = formKey;
    _negotiationSearchController = negotiationSearchController;
    _saveActiveOrder = saveActiveOrder;
    _remoteConfig = remoteConfig;
  }

  OrderHeader? get orderHeader => _orderHeader;
  Customer? get customer =>
      _retrieveCustomer(NoParams()).fold((l) => null, (r) => r);
  User? get user => _getUser(NoParams()).fold((l) => null, (r) => r);
  Company? get company =>
      _retrieveCompany(NoParams()).fold((l) => null, (r) => r);
  bool get showMoreFields => _showMoreFields;
  bool get hasUserFields =>
      _orderHeader?.sellerId != null &&
      _orderHeader?.company != null &&
      _orderHeader?.resultCenter != null;
  List<Company> get companies => _companies;
  List<Operation> get operations => _operations;
  List<OutputType> get outputTypes => _outputTypes;
  List<Negotiation> get negotiations =>
      _filteredNegotiations.isEmpty ? _negotiations : _filteredNegotiations;
  GlobalKey<FormState> get formKey => _formKey;
  TextEditingController get negotiationSearchController =>
      _negotiationSearchController;

  bool get hasOrderHeaderInfoLoaded =>
      _companies.isNotEmpty &&
      _operations.isNotEmpty &&
      _outputTypes.isNotEmpty;

  num get operationTypeId {
    late num operationTypeId;
    final activeOrder = getIt<OrderWalletCubit>().activeOrder;

    if (activeOrder?.operationTypeId != null) {
      operationTypeId = activeOrder!.operationTypeId!;
    } else {
      operationTypeId = (getIt<MenuCubit>().user?.profile?.isB2B ?? false)
          ? _orderHeader?.operation?.id ?? _defaultB2BOrderHeader.operation!.id
          : _defaultOperationId;
    }

    return operationTypeId;
  }

  Future<void> loadHeaderInfo() async {
    emit(OrderHeaderLoading());

    final companyResult = await _getCompanies(NoParams());
    final operationsResult = await _getOperations(NoParams());
    final outputTypesResult = await _getOutputTypes(NoParams());

    companyResult.fold(
      (failure) {
        emit(OrderHeaderError(
          title: Helpers.mapFailureToTitle(failure),
          message: Helpers.mapFailureToMessage(failure),
        ));
      },
      (companyResult) {
        _companies.clear();
        companyResult.sort((a, b) => a.id.compareTo(b.id));
        _companies.addAll(companyResult);
      },
    );

    if (companyResult.isLeft()) {
      return;
    }

    operationsResult.fold(
      (failure) {
        emit(OrderHeaderError(
          title: Helpers.mapFailureToTitle(failure),
          message: Helpers.mapFailureToMessage(failure),
        ));
      },
      (operationsResult) {
        _operations.clear();
        _operations.addAll(operationsResult);
      },
    );

    if (operationsResult.isLeft()) {
      return;
    }

    outputTypesResult.fold(
      (failure) {
        emit(OrderHeaderError(
          title: Helpers.mapFailureToTitle(failure),
          message: Helpers.mapFailureToMessage(failure),
        ));
      },
      (outputTypesResult) {
        _outputTypes.clear();
        _outputTypes.addAll(outputTypesResult);
      },
    );

    if (outputTypesResult.isLeft()) {
      return;
    }

    if (_orderHeader == null) {
      initOrderHeader();

      Operation? operation;

      if (user?.profile?.isB2B ?? false) {
        final orderHeaderB2b = await getBaseB2BOrderHeader();

        operation =
            orderHeaderB2b.operation ?? _defaultB2BOrderHeader.operation;
      } else {
        operation = _operations.firstWhere(
          (operation) => operation.id == operationTypeId,
        );
      }

      setOperation(
        operation: operation,
      );

      setOutputType(
        outputType: _outputTypes.firstWhere(
          (outputType) => outputType.name == _defaultOutputTypeValue,
          orElse: () => _outputTypes.first,
        ),
      );
      setOrigin(origin: _defaultOrigin);

      setStockCompany(
        stockCompany: _companies.firstWhere(
          (companyResult) => companyResult.id == company?.id,
        ),
      );
    }

    final negotiationResult = await _getNegotiationsByOperationType(
      GetNegotiationsByOperationTypeParams(
        operationTypeId: _orderHeader?.operation?.id ?? operationTypeId,
      ),
    );

    negotiationResult.fold(
      (failure) {
        emit(OrderHeaderError(
          title: Helpers.mapFailureToTitle(failure),
          message: Helpers.mapFailureToMessage(failure),
        ));
      },
      (negotiations) {
        _negotiations.clear();
        _negotiations.addAll(negotiations);
      },
    );

    if (negotiationResult.isLeft()) {
      return;
    }

    if (orderHeader?.negotiation == null) {
      setNegotiation(
        negotiation: _negotiations.firstWhere(
          (negotiation) => negotiation.negotiationId == _defaultNegotiationId,
        ),
      );
    }

    if (orderHeader?.stockCompany == null) {
      setStockCompany(
        stockCompany: _companies.firstWhere(
          (companyResult) => companyResult.id == company?.id,
        ),
      );
    }

    if (orderHeader?.origin == null) {
      setOrigin(origin: _defaultOrigin);
    }

    if (orderHeader?.outputType == null) {
      setOutputType(
        outputType: _outputTypes.firstWhere(
          (outputType) => outputType.name == _defaultOutputTypeValue,
          orElse: () => _outputTypes.first,
        ),
      );
    }

    emit(
      OrderHeaderLoaded(orderHeader: _orderHeader),
    );
  }

  void initOrderHeader() {
    emit(OrderHeaderLoading());
    _orderHeader = OrderHeader(isPendingOrder: false);
    emit(OrderHeaderLoaded(orderHeader: _orderHeader!));
  }

  void onNegotiationSearchChanged(String term) {
    emit(OrderHeaderLoading());
    if (term.isEmpty) {
      emit(OrderHeaderLoaded());
      return;
    }

    _filteredNegotiations.clear();

    if (Helpers.isNumeric(term)) {
      _filteredNegotiations.addAll(
        _negotiations.where(
          (negotiation) => negotiation.negotiationId == int.parse(term),
        ),
      );
    } else {
      _filteredNegotiations.addAll(
        _negotiations.where(
          (negotiation) => negotiation.description.toLowerCase().contains(term),
        ),
      );
    }

    emit(OrderHeaderLoaded());
  }

  Future<void> setUserFields() async {
    if (getIt<MenuCubit>().user?.profile?.isB2B ?? false) {
      await setB2BFields();
    } else {
      setSellerFields();
    }
  }

  void setSellerFields() {
    _orderHeader!.sellerId = user!.sellerId;
    _orderHeader!.company = _companies.firstWhere(
      (company) => company.id == user?.company?.id,
    );
    _orderHeader?.resultCenter = user?.resultCenter;
  }

  Future<void> setB2BFields() async {
    //Pega o cabeçalho padrão do B2B pelo Firebase
    _orderHeader ??= await getBaseB2BOrderHeader();

    //Vendedor do usuário logado
    _orderHeader!.sellerId = user!.sellerId;

    //Tenta encontrar uma empresa na lista, caso não encontre, pega a empresa do usuário logado
    final companies = getIt<CompanySelectorCubit>().companies;
    _orderHeader!.company = companies.firstWhere(
      (company) => company.id == user?.company?.id,
      orElse: () => user!.company!,
    );

    //Empresa de estoque sempre da que está cacheada, caso não encontre, pega a empresa do usuário logado
    _orderHeader?.stockCompany = company ?? _orderHeader?.company;

    //Centro de resultado do usuário logado
    _orderHeader?.resultCenter = user?.resultCenter;

    //Cliente do usuário logado
    _orderHeader?.customer = user?.customer;
  }

  Future<void> setCustomer({Customer? customer}) async {
    emit(OrderHeaderLoading());
    _orderHeader!.customer = customer ?? this.customer;

    _hasDebitFinance = await getIt<OrderWalletCubit>()
        .searchCustomerHasDebit(customerId: customer?.id.toString());

    emit(OrderHeaderLoaded(orderHeader: _orderHeader!));
  }

  void setNegotiation({Negotiation? negotiation}) {
    emit(OrderHeaderLoading());
    _orderHeader!.negotiation = negotiation;
    emit(OrderHeaderLoaded(orderHeader: _orderHeader!));
  }

  void setStockCompany({Company? stockCompany}) {
    emit(OrderHeaderLoading());
    _orderHeader!.stockCompany = stockCompany;
    emit(OrderHeaderLoaded(orderHeader: _orderHeader!));
  }

  void setCompany({Company? company}) {
    emit(OrderHeaderLoading());
    _orderHeader!.company = company;
    emit(OrderHeaderLoaded(orderHeader: _orderHeader!));
  }

  void setOperation({Operation? operation}) {
    emit(OrderHeaderLoading());
    _orderHeader!.operation = operation;
    emit(OrderHeaderLoaded(orderHeader: _orderHeader!));
  }

  void setResultCenter({ResultCenter? resultCenter}) {
    emit(OrderHeaderLoading());
    _orderHeader!.resultCenter = resultCenter;
    emit(OrderHeaderLoaded(orderHeader: _orderHeader!));
  }

  void setSellerId({num? sellerId}) {
    emit(OrderHeaderLoading());
    _orderHeader!.sellerId = sellerId;
    emit(OrderHeaderLoaded(orderHeader: _orderHeader!));
  }

  void setOutputType({OutputType? outputType}) {
    emit(OrderHeaderLoading());
    _orderHeader!.outputType = outputType;
    emit(OrderHeaderLoaded(orderHeader: _orderHeader!));
  }

  void setOrigin({Origin? origin}) {
    emit(OrderHeaderLoading());
    _orderHeader!.origin = origin;
    emit(OrderHeaderLoaded(orderHeader: _orderHeader!));
  }

  void toggleShowMoreFields() {
    emit(OrderHeaderLoading(showLoading: false));
    _showMoreFields = !_showMoreFields;
  }

  void stopLoading() {
    emit(OrderHeaderLoaded());
  }

  Future<OrderHeader> getBaseB2BOrderHeader() async {
    final remoteConfig = _remoteConfig.call(
      NoParams(),
    );

    return remoteConfig.fold(
      (failure) {
        log(
          'RemoteConfig: B2B_DEFAULT_ORDER_HEADER not found',
          name: 'OrderHeaderCubit',
        );
        return _defaultB2BOrderHeader;
      },
      (remoteConfig) async {
        await remoteConfig.fetchAndActivate();
        final remoteConfigJson = remoteConfig.getString(
          'B2B_DEFAULT_ORDER_HEADER',
        );

        if (remoteConfigJson.isEmpty) {
          log(
            'RemoteConfig: B2B_DEFAULT_ORDER_HEADER is empty',
            name: 'OrderHeaderCubit',
          );
          return _defaultB2BOrderHeader;
        }

        log(
          'RemoteConfig: B2B_DEFAULT_ORDER_HEADER: $remoteConfigJson',
          name: 'OrderHeaderCubit',
        );

        final remoteConfigDefaultOrderHeader = OrderHeaderModel.fromJson(
          json: jsonDecode(remoteConfigJson),
        );

        return remoteConfigDefaultOrderHeader;
      },
    );
  }

  Future<void> createOrderHeader({
    required Function() onOrderHeaderCreated,
    Function(OrderHeaderError error)? onError,
  }) async {
    emit(OrderHeaderLoading());

    await setUserFields();

    final result = await _upsertOrderHeader(
      UpsertOrderHeaderParams(
        orderHeader: _orderHeader!,
        stage: OrderWalletStage.header,
      ),
    );

    result.fold(
      (failure) {
        emit(
          OrderHeaderError(
            title: Helpers.mapFailureToTitle(failure),
            message: Helpers.mapFailureToMessage(failure),
          ),
        );
        onError?.call(
          OrderHeaderError(
            title: Helpers.mapFailureToTitle(failure),
            message: Helpers.mapFailureToMessage(failure),
          ),
        );
      },
      (orderId) async {
        final activeOrderSaved = await saveActiveOrder(orderId: orderId);

        if (!activeOrderSaved) {
          return;
        }

        await getIt<CompanySelectorCubit>().selectCompany(
          company: _orderHeader!.stockCompany,
        );

        if (_orderHeader?.negotiation != null) {
          await getIt<NegotiationCubit>().selectNegotiation(
            _orderHeader!.negotiation!,
          );
        }

        getIt<NegotiationCubit>().loadNegotiations();

        onOrderHeaderCreated();
        _orderHeader = null;

        getIt<OrderWalletCubit>().changeStage(
          OrderWalletStage.items.filteredIndex,
          loadOrder: false,
        );

        emit(
          OrderHeaderInitial(),
        );
      },
    );
  }

  Future<bool> saveActiveOrder({required int orderId}) async {
    final activeOrder = ActiveOrder(
      id: orderId,
      customerId: _orderHeader!.customer!.id,
      corporativeName: _orderHeader!.customer!.corporateName,
      negotiation: _orderHeader!.negotiation,
      operationTypeId: operationTypeId,
      date: DateTime.now(),
    );

    final result = await _saveActiveOrder(
      SaveActiveOrderParams(
        activeOrder: activeOrder,
      ),
    );

    return result.fold(
      (failure) {
        emit(OrderHeaderError(
          title: Helpers.mapFailureToTitle(failure),
          message: Helpers.mapFailureToMessage(failure),
        ));
        return false;
      },
      (success) {
        return true;
      },
    );
  }
}
