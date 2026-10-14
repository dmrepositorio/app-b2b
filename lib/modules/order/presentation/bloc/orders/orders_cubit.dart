// Dart imports:
import 'dart:async';
import 'dart:developer';

// Flutter imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/company/domain/entities/company.dart';
import 'package:app_jspecas/modules/company/domain/usecases/get_companies.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer.dart';
import 'package:app_jspecas/modules/customer/domain/usecases/retrieve_customer.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/order/data/models/order_filters_model.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_filters.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_listing_sort.dart';
import 'package:app_jspecas/modules/order/domain/usecases/retrieve_filters.dart';
import 'package:app_jspecas/modules/order/domain/usecases/save_filters_orders.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/presentation/bloc/negotiation_cubit.dart';
import 'package:app_jspecas/modules/order/modules/operation/domain/entities/operation.dart';
import 'package:app_jspecas/modules/order/modules/operation/domain/usecases/get_operations.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_state.dart';
import 'package:app_jspecas/modules/order/presentation/pages/orders_page.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/auth/domain/entities/user.dart';
import 'package:app_jspecas/modules/auth/domain/usecases/get_user.dart';
import 'package:app_jspecas/modules/order/domain/entities/active_order.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_listing.dart';
import 'package:app_jspecas/modules/order/domain/usecases/delete_order.dart';
import 'package:app_jspecas/modules/order/domain/usecases/get_order.dart';
import 'package:app_jspecas/modules/order/domain/usecases/get_orders.dart';
import 'package:app_jspecas/modules/order/domain/usecases/retrieve_active_order.dart';
import 'package:app_jspecas/modules/order/domain/usecases/save_active_order.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/orders/orders_states.dart';
import 'package:app_jspecas/modules/product/domain/usecases/search_products.dart';

enum DateType { start, end }

class OrdersCubit extends Cubit<OrdersState> {
  late final GetOrders _getOrders;
  // ignore: unused_field
  late final GetOrder _getOrder;
  late final GetUser _getUser;
  late final GetCompanies _getCompanies;
  late final GetOperations _getOperations;
  late final SaveActiveOrder _saveActiveOrder;
  late final SaveFilters _saveFilters;
  late final RetrieveFilters _retrieveFilters;
  late final RetrieveActiveOrder _retrieveActiveOrder;
  late final RetrieveCustomer _retrieveCustomer;
  late final DeleteOrder _deleteOrder;
  OrdersPageType? _typeFilter;
  SortType _sortType = SortType.desc;
  SortField _sortField = SortField.date;
  SortType get sortType => _sortType;

  final TextEditingController _searchController = TextEditingController();
  final List<OrderListing> _orders = [];

  late String? _selectedSortOption;
  late Company? _selectedCompany;

  late final List<Company> _companies = [];
  late final List<Operation> _operations = [];

  int _page = 0;
  bool _hasReachedMax = false;

  bool isScrolling = false;
  late final GlobalKey<FormState> _formKey;
  late final ScrollController _scrollController;

  OrdersCubit({
    required GetOrders getOrders,
    required GetOrder getOrder,
    required GetUser getUser,
    required SaveActiveOrder saveActiveOrder,
    required RetrieveActiveOrder retrieveActiveOrder,
    required RetrieveCustomer retrieveCustomer,
    required DeleteOrder deleteOrder,
    required GlobalKey<FormState> formKey,
    required GetCompanies getCompanies,
    required SaveFilters saveFilters,
    required RetrieveFilters retrieveFilters,
    required GetOperations getOperations,
    required ScrollController scrollController,
  }) : super(OrdersInitial()) {
    _getOrders = getOrders;
    _getOrder = getOrder;
    _getUser = getUser;
    _saveActiveOrder = saveActiveOrder;
    _retrieveActiveOrder = retrieveActiveOrder;
    _retrieveCustomer = retrieveCustomer;
    _deleteOrder = deleteOrder;
    _formKey = formKey;
    _getCompanies = getCompanies;
    _getOperations = getOperations;
    _saveFilters = saveFilters;
    _retrieveFilters = retrieveFilters;
    _selectedSortOption = "Data Neg.1";
    _scrollController = scrollController;

    _scrollController.addListener(() {
      if ((_scrollController.position.pixels >=
              (_scrollController.position.maxScrollExtent - 400)) &&
          state is! OrdersLoading) {
        infiniteScroll();
      }
    });
  }

  OrderFiltersModel get filters =>
      _retrieveFilters(NoParams()).getOrElse(() => const OrderFiltersModel());

  TextEditingController get searchController => _searchController;
  DateTimeRange? get dateRange => filters.dateRange;
  OrderStatus? get selectedStatus => filters.status;
  Operation? get selectedTop => filters.operation;
  Company? get company => _selectedCompany;
  String? get selectedSortOption => _selectedSortOption;
  List<Operation> get operations => _operations;
  List<OrderListing> get orders => _orders;
  bool get hasLoadedCompanies => _companies.isNotEmpty;
  bool get hasLoadedOperations => _operations.isNotEmpty;
  bool get hasReachedMax => _hasReachedMax;
  int get page => _page;
  User? get user => _getUser(NoParams()).fold((l) => null, (user) => user);
  ActiveOrder? get activeOrder => _retrieveActiveOrder(NoParams())
      .fold((l) => null, (activeOrder) => activeOrder);
  Customer? get customer =>
      _retrieveCustomer(NoParams()).fold((l) => null, (customer) => customer);
  GlobalKey<FormState> get formKey => _formKey;

  ScrollController get scrollController => _scrollController;

  List<OrderListing> get activeOrders => _orders
      .where((order) =>
          order.isInProgress &&
          (order.clearancesLength ?? 0) == 0 &&
          !order.isConfirmedBySystem)
      .toList();

  void setLoading() {
    emit(OrdersLoading());
  }

  void infiniteScroll() {
    _page++;
    if (!_hasReachedMax && state is OrdersLoaded) {
      loadOrders();
    }
  }

  void resetPageAndOrders() {
    _page = 0;
    _hasReachedMax = false;
    if (_orders.isNotEmpty) {
      _orders.clear();
    }
  }

  void setOrdersPageType(OrdersPageType type, {bool loadOrder = true}) {
    if (type != _typeFilter) {
      resetPageAndOrders();
    }

    if (loadOrder && _orders.isEmpty && type != _typeFilter) {
      _typeFilter = type;
      loadOrders();
      return;
    }
    _typeFilter = type;
  }

  Future<void> loadCompanies() async {
    if (_companies.isNotEmpty) {
      return;
    }
    final companyResult = await _getCompanies(NoParams());
    companyResult.fold(
      (failure) {
        return emit(
          OrdersError(
            message: Helpers.mapFailureToMessage(failure),
          ),
        );
      },
      (companyResult) {
        _companies.clear();
        _companies.add(const Company(
          id: 0,
          fantasyName: 'Todas',
          corporateName: '',
          document: '',
          pricingTableId: 0,
        ));
        companyResult.sort((a, b) => a.id.compareTo(b.id));
        _companies.addAll(companyResult);
      },
    );

    if (companyResult.isLeft()) {
      return;
    }
  }

  Future<void> loadOperations() async {
    if (_operations.isNotEmpty) {
      return;
    }
    final operationResult = await _getOperations(NoParams());
    operationResult.fold(
      (failure) {
        return emit(
          OrdersError(
            message: Helpers.mapFailureToMessage(failure),
          ),
        );
      },
      (operationsResult) {
        _operations.clear();
        _operations.addAll(operationsResult);
      },
    );
  }

  void resetFilters() {
    updateFilters();
  }

  Future<void> updateFilters({OrderFilters? filters}) async {
    filters ??= const OrderFilters();
    final result = await _saveFilters.call(SaveFiltersOrdersParams(
      filters: filters,
    ));
    result.fold(
      (failure) {
        emit(OrdersError(
          message: Helpers.mapFailureToMessage(failure),
        ));
      },
      (filtersResult) {
        emit(
          OrdersLoaded(
            orders: _orders,
            filters: filters,
          ),
        );
      },
    );
  }

  void toggleSortOrder(SortType sortType, SortField sortField) {
    _sortField = sortField;
    _sortType = sortType;

    resetPageAndOrders();
    loadOrders();
  }

  void setSelectedSortOption(String? option) {
    _selectedSortOption = option;
  }

  Future<void> setActiveOrder({required OrderListing order}) async {
    emit(OrdersLoading());
    final activeOrder = ActiveOrder(
      id: order.id.toInt(),
      customerId: order.customerId,
      corporativeName: order.customerName,
      date: order.negotiationDate,
      negotiation: order.negotiation,
      operationTypeId: order.operationType,
    );

    final result = await _saveActiveOrder(
      SaveActiveOrderParams(activeOrder: activeOrder),
    );

    emit(OrdersLoaded(
      orders: _orders,
      filters: filters,
    ));

    result.fold(
      (failure) {
        emit(
          OrdersError(
            message: Helpers.mapFailureToMessage(failure),
          ),
        );
      },
      (_) {
        // updateFilters();
        final cubit = getIt<OrderWalletCubit>();
        getIt<NegotiationCubit>()
          ..loadNegotiations()
          ..updateNegotiationIndicator(toggleState: true);
        cubit.changeStage(
          OrderWalletStage.items.filteredIndex,
          loadOrder: false,
        );
        emit(
          OrdersLoaded(
            orders: _orders,
            filters: filters,
          ),
        );
      },
    );
  }

  Future<void> loadOrders() async {
    OrderFiltersModel? finalFilters;
    if ((getIt<MenuCubit>().user?.profile?.isB2B ?? false)) {
      if ((_typeFilter?.value ?? OrdersPageType.completed) == 'completed') {
        finalFilters = filters.copyWith(status: OrderStatus.completed);
      } else {
        finalFilters = filters.copyWith(status: OrderStatus.unconfirmed);
      }
    } else {
      finalFilters = filters;
    }

    emit(
      OrdersLoading(
        showLoading: _page == 0,
        oldOrders: _orders,
      ),
    );

    if (_page == 0 && _orders.isNotEmpty) {
      log('Orders already loaded', name: 'OrdersCubit');
      emit(
        OrdersLoaded(
          orders: _orders,
          filters: finalFilters,
        ),
      );
      return;
    }

    late num? customerId;

    late num? sellerId;

    if (user?.profile?.isB2B ?? false) {
      sellerId = null;
      if (user?.customer != null) {
        customerId = user!.customer!.id;
      } else if (activeOrder?.customerId != null) {
        customerId = activeOrder!.customerId;
      } else if (customer != null) {
        customerId = customer!.id;
      } else {
        emit(
          OrdersError(
            message: 'Não foi possível carregar os pedidos.',
          ),
        );
        return;
      }
    } else {
      sellerId = user?.sellerId;
      customerId = null;
    }

    final result = await _getOrders(
      GetOrdersParams(
        sortField: _sortField,
        sortType: _sortType,
        sellerId: sellerId,
        customerId: customerId,
        filters: finalFilters,
        search: _searchController.text,
        page: _page,
      ),
    );

    result.fold(
      (failure) {
        emit(
          OrdersError(
            message: Helpers.mapFailureToMessage(failure),
          ),
        );
      },
      (orders) {
        // _orders.clear();
        if (orders.isEmpty) {
          _hasReachedMax = true;
        }
        _orders.addAll(orders);
        emit(
          OrdersLoaded(
            filters: finalFilters,
            orders: _orders,
          ),
        );
        // updateFilters();
      },
    );
  }

  Future<void> deleteOrder({required OrderListing order}) async {
    emit(OrdersLoading());

    if (order.operationType == null) {
      emit(
        OrdersError(
          message: 'Não foi possível excluir o pedido.',
        ),
      );
      return;
    }

    final result = await _deleteOrder(
      DeleteOrderParams(
        orderId: order.id.toInt(),
        operationType: order.operationType!.toInt(),
      ),
    );

    result.fold(
      (failure) {
        emit(
          OrdersError(
            message: Helpers.mapFailureToMessage(failure),
          ),
        );
      },
      (_) async {
        resetPageAndOrders();
        await loadOrders();
      },
    );
  }
}
