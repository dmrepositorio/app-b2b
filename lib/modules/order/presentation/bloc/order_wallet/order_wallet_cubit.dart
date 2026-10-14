// ignore_for_file: unused_field

// Dart imports:
import 'dart:async';
import 'dart:developer';
import 'dart:math' show Random;

// Flutter imports:
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/modules/address/domain/entities/address.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer_debit_finance.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer_graph_indicator.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer_indicator.dart';
import 'package:app_jspecas/modules/customer/domain/usecases/get_customer_debit_finance.dart';
import 'package:app_jspecas/modules/customer/domain/usecases/get_customer_graph_indicators.dart';
import 'package:app_jspecas/modules/customer/domain/usecases/get_customer_indicators.dart';
import 'package:app_jspecas/modules/customer/presentation/bloc/customer_creator/customer_creator_cubit.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/order/domain/usecases/get_boleto_pdf.dart';
import 'package:app_jspecas/modules/order/domain/usecases/initiate_external_user_order.dart';
import 'package:app_jspecas/modules/order/domain/usecases/save_active_order.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_header/order_header_cubit.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/presentation/bloc/negotiation_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_shipping/order_shipping_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/orders/orders_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_wallet/order_wallet_stage/shipping/card_shipping.dart';
import 'package:checkout/module/payments/presentation/pages/payments_select_page.dart';
import 'package:checkout/module/safelink/data/models/address_model.dart';
import 'package:checkout/module/safelink/data/models/customer_model.dart';
import 'package:checkout/module/safelink/data/models/item_order_model.dart';
import 'package:checkout/module/safelink/data/models/payment_safe_link_entry_model.dart';
import 'package:checkout/module/payments/domain/entities/card_payment_info.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/auth/domain/entities/user.dart';
import 'package:app_jspecas/modules/auth/domain/usecases/get_user.dart';
import 'package:app_jspecas/modules/clearance/domain/entities/clearance.dart';
import 'package:app_jspecas/modules/clearance/domain/usecases/get_clearances_by_order_id.dart';
import 'package:app_jspecas/modules/company/domain/entities/company.dart';
import 'package:app_jspecas/modules/company/domain/usecases/retrieve_company.dart';
import 'package:app_jspecas/modules/company/presentation/bloc/company_selector_cubit.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer.dart';
import 'package:app_jspecas/modules/customer/domain/usecases/retrieve_customer.dart';
import 'package:app_jspecas/modules/order/domain/entities/active_order.dart';
import 'package:app_jspecas/modules/order/domain/entities/order.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_info.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_item.dart';
import 'package:app_jspecas/modules/order/domain/usecases/confirm_order.dart';
import 'package:app_jspecas/modules/order/domain/usecases/delete_active_order.dart';
import 'package:app_jspecas/modules/order/domain/usecases/delete_order.dart';
import 'package:app_jspecas/modules/order/domain/usecases/delete_order_item.dart';
import 'package:app_jspecas/modules/order/domain/usecases/get_order.dart';
import 'package:app_jspecas/modules/order/domain/usecases/get_order_info.dart';
import 'package:app_jspecas/modules/order/domain/usecases/get_orders.dart';
import 'package:app_jspecas/modules/order/domain/usecases/retrieve_active_order.dart';
import 'package:app_jspecas/modules/order/domain/usecases/retrieve_order_stage.dart';
import 'package:app_jspecas/modules/order/domain/usecases/update_order_stage.dart';
import 'package:app_jspecas/modules/order/domain/usecases/upsert_order_header.dart';
import 'package:app_jspecas/modules/order/domain/usecases/upsert_order_item.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/domain/entities/negotiation.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/domain/entities/subnegotiation.dart';
import 'package:app_jspecas/modules/order/modules/operation/domain/entities/operation.dart';
import 'package:app_jspecas/modules/order/modules/origin/domain/entities/origin.dart';
import 'package:app_jspecas/modules/order/modules/output_type/domain/entities/output_type.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_state.dart';
import 'package:app_jspecas/modules/princing_table/domain/entities/pricing_table.dart';
import 'package:app_jspecas/modules/princing_table/domain/usecases/get_cached_pricing_table.dart';
import 'package:app_jspecas/modules/product/domain/entities/product.dart';
import 'package:app_jspecas/modules/product/domain/usecases/search_products.dart';
import 'package:app_jspecas/modules/shipping/domain/entities/shipping_company.dart';
import 'package:app_jspecas/modules/shipping/domain/entities/shipping_option.dart';
import 'package:app_jspecas/modules/shipping/domain/entities/shipping_type.dart';
import 'package:app_jspecas/modules/shipping/domain/usecases/shipping_company/get_shipping_companies.dart';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:go_router/go_router.dart';
import 'package:universal_html/html.dart' as html;

enum OrderPendingType {
  customer,
}

class OrderWalletCubit extends Cubit<OrderWalletState> {
  late final GetOrder _getOrder;
  late final UpsertOrderHeader _upsertOrderHeader;
  late final UpsertOrderItem _upsertOrderItem;
  late final DeleteOrderItem _deleteOrderItem;
  late final DeleteOrder _deleteOrder;
  late final GetOrderInfo _getOrderInfo;
  late final ConfirmOrder _confirmOrder;

  late final GetOrders _getOrders;

  late final UpdateOrderStage _updateOrderStage;
  late final RetrieveOrderStage _retrieveOrderStage;

  late final SaveActiveOrder _saveActiveOrder;
  late final RetrieveActiveOrder _retrieveActiveOrder;
  late final DeleteActiveOrder _deleteActiveOrder;

  late final GetShippingCompanies _getShippingCompanies;
  late final RetrieveCompany _retrieveCompany;
  late final RetrieveCustomer _retrieveCustomer;

  late final GetUser _getUser;
  late final SearchProducts _searchProducts;
  late final GetCachedPricingTable _getCachedPricingTable;
  late final GetClearancesByOrderId _getClearancesByOrderId;
  late final GetCustomerIndicators _getCustomerIndicators;
  late final GetCustomerGraphIndicators _getCustomerGraphIndicators;
  late final GetCustomerDebitFinance _getCustomerDebitFinance;

  late final InitiateExternalUserOrder _initiateExternalUserOrder;
  late final GetBoletoPdf _getBoletoPdf;

  Order? _order;
  OrderInfo? _orderInfo;
  int _stepperIndex = (getIt<MenuCubit>().user?.profile?.isB2B ?? false)
      ? 0
      : 1; // Sempre inicia no segundo passo, caso seja b2b inicia no primeiro
  bool _isEditing = false;
  bool _isShowingError = false;
  bool _forceOrdersRefresh = false;
  Map<Product, int>? _selectedProduct;
  Timer? _debounce;
  Timer? shippingPriceDebounce;
  Timer? observationDebounce;
  Timer? internalObservationDebounce;
  bool _hasAvailablePayments = false;
  num? _oldCustomerId;
  CustomerDebitFinance? _hasDebitFinance;

  PaymentSafeLinkEntryModel? _paymentSafeLinkEntryModel;
  Address? customerAddressSearch;

  final List<Clearance> _clearances = [];
  final List<ShippingCompany> _shippingCompanies = [];
  CustomerGroupIndicators? _customerIndicators;
  CustomerGraphIndicator? _customerGraphIndicators;

  late final ScrollController _scrollController;
  late final GlobalKey<FormState> _shippingFormKey;
  late final GlobalKey<FormState> _userFormKey;
  late final TextEditingController _shippingCompanySearchController;
  late final TextEditingController _shippingPriceController;
  late final TextEditingController _orderNumberController;
  late final TextEditingController _subNegotiationSearchController;
  late final TextEditingController _internalObservationController;
  late final TextEditingController _observationController;
  late final DraggableScrollableController _draggableScrollableSheetController;
  late final FocusNode _shippingPriceFocusNode;

  OrderWalletCubit({
    required GetOrder getOrder,
    required UpsertOrderHeader upsertOrderHeader,
    required UpsertOrderItem upsertOrderItem,
    required DeleteOrderItem deleteOrderItem,
    required DeleteOrder deleteOrder,
    required GetOrderInfo getOrderInfo,
    required ConfirmOrder confirmOrder,
    required GetOrders getOrders,
    required GetCustomerIndicators getCustomerIndicators,
    required GetCustomerGraphIndicators getCustomerGraphIndicators,
    required GetCustomerDebitFinance getCustomerDebitFinance,
    required UpdateOrderStage updateOrderStage,
    required RetrieveOrderStage retrieveOrderStage,
    required SaveActiveOrder saveActiveOrder,
    required RetrieveActiveOrder retrieveActiveOrder,
    required DeleteActiveOrder deleteActiveOrder,
    required GetShippingCompanies getShippingCompanies,
    required RetrieveCompany retrieveCompany,
    required RetrieveCustomer retrieveCustomer,
    required GetUser getUser,
    required SearchProducts searchProducts,
    required GetCachedPricingTable getCachedPricingTable,
    required GetClearancesByOrderId getClearancesByOrderId,
    required InitiateExternalUserOrder initiateExternalUserOrder,
    required ScrollController scrollController,
    required GlobalKey<FormState> shippingFormKey,
    required GlobalKey<FormState> userFormKey,
    required TextEditingController shippingCompanySearchController,
    required TextEditingController shippingPriceController,
    required TextEditingController subNegotiationSearchController,
    required TextEditingController observationController,
    required TextEditingController internalObservationController,
    required DraggableScrollableController draggableScrollableSheetController,
    required FocusNode shippingPriceFocusNode,
    required GetBoletoPdf getBoletoPdf,
  }) : super(OrderWalletInitial()) {
    _getOrder = getOrder;
    _deleteOrderItem = deleteOrderItem;
    _deleteOrder = deleteOrder;
    _confirmOrder = confirmOrder;
    _getOrders = getOrders;
    _getOrderInfo = getOrderInfo;
    _upsertOrderHeader = upsertOrderHeader;
    _upsertOrderItem = upsertOrderItem;
    _updateOrderStage = updateOrderStage;
    _retrieveOrderStage = retrieveOrderStage;
    _saveActiveOrder = saveActiveOrder;
    _retrieveActiveOrder = retrieveActiveOrder;
    _deleteActiveOrder = deleteActiveOrder;
    _getShippingCompanies = getShippingCompanies;
    _retrieveCompany = retrieveCompany;
    _retrieveCustomer = retrieveCustomer;
    _getUser = getUser;
    _searchProducts = searchProducts;
    _getCachedPricingTable = getCachedPricingTable;
    _getClearancesByOrderId = getClearancesByOrderId;
    _initiateExternalUserOrder = initiateExternalUserOrder;
    _scrollController = scrollController;
    _shippingFormKey = shippingFormKey;
    _userFormKey = userFormKey;
    _shippingCompanySearchController = shippingCompanySearchController;
    _shippingPriceController = shippingPriceController;
    _subNegotiationSearchController = subNegotiationSearchController;
    _observationController = observationController;
    _internalObservationController = internalObservationController;
    _draggableScrollableSheetController = draggableScrollableSheetController;
    _shippingPriceFocusNode = shippingPriceFocusNode;
    _getCustomerIndicators = getCustomerIndicators;
    _getCustomerGraphIndicators = getCustomerGraphIndicators;
    _getCustomerDebitFinance = getCustomerDebitFinance;
    _getBoletoPdf = getBoletoPdf;

    _shippingPriceFocusNode.addListener(() {
      if (!_shippingPriceFocusNode.hasFocus) {
        toggleEditing(shouldToggle: false);
      }
    });
  }

  List<OrderWalletStageData> get stagesFiltered {
    final toRemove = <OrderWalletStage?>[
      (getIt<MenuCubit>().user?.profile?.isB2B ?? true)
          ? null
          : ((_order?.orderHeader.isOrder ?? false) && _hasAvailablePayments)
              ? null
              : OrderWalletStage.payment,
      (getIt<MenuCubit>().user?.profile?.isB2B ?? false)
          ? OrderWalletStage.header
          : null,
      (getIt<MenuCubit>().user?.profile?.isB2B ?? false)
          ? OrderWalletStage.result
          : null,
      !(order?.orderHeader.isOrder ?? true) ? OrderWalletStage.payment : null,
    ];

    final filteredList = OrderWalletStage.values
        .where((stage) => !toRemove.contains(stage))
        .toList();

    return List.generate(
      filteredList.length,
      (i) => OrderWalletStageData(filteredList[i], i),
    );
  }

  CustomerGroupIndicators? get customerIndicator => _customerIndicators;
  CustomerGraphIndicator? get customerGraphIndicators =>
      _customerGraphIndicators;

  Order? get order => _order;
  OrderInfo? get orderInfo => _orderInfo;
  ActiveOrder? get activeOrder =>
      _retrieveActiveOrder(NoParams()).getOrElse(() => null);
  User? get user => _getUser(NoParams()).fold((l) => null, (r) => r);
  Customer? get customer =>
      _retrieveCustomer(NoParams()).fold((l) => null, (r) => r);
  int get stepperIndex => _stepperIndex;
  int? get productsLength {
    if (_order == null) {
      return null;
    }

    if (_order!.items.isEmpty) {
      return null;
    }

    return _order?.items.map((e) => e.quantity).reduce((a, b) => a + b) ?? 0;
  }

  bool get hasAvailablePayments => _hasAvailablePayments;

  CustomerDebitFinance? get hasDebitFinance => _hasDebitFinance;

  PaymentSafeLinkEntryModel? get paymentSafeLinkEntryModel =>
      _paymentSafeLinkEntryModel;

  bool get isEditing => _isEditing;
  bool get isShowingError => _isShowingError;
  bool get forceOrdersRefresh => _forceOrdersRefresh;
  bool get hasValidActiveOrder =>
      activeOrder != null && activeOrder!.customerId != null;
  Map<Product, int>? get selectedProduct => _selectedProduct;
  Timer? get debounce => _debounce;
  Company? get cachedCompany =>
      _retrieveCompany(NoParams()).getOrElse(() => null);
  PricingTable? get pricingTable =>
      _getCachedPricingTable(NoParams()).fold((l) => null, (r) => r);
  Negotiation? get selectedNegotiation => _order?.orderHeader.negotiation;
  OrderWalletStage get orderStage =>
      _retrieveOrderStage(NoParams()).getOrElse(() => OrderWalletStage.items) ??
      OrderWalletStage.items;
  List<Clearance> get clearances => _clearances;
  String get orderTitle {
    log('Order ID from order: ${_order?.orderHeader.id}');
    log('Order ID from active order: ${activeOrder?.id}');
    if (_order == null) {
      return 'Carregando...';
    }
    final num? orderId = _order!.orderHeader.id ?? activeOrder?.id;

    late final int productsLength;
    if (_order?.items.isEmpty ?? true) {
      productsLength = 0;
    } else {
      productsLength =
          (_order?.items.map((e) => e.quantity).reduce((a, b) => a + b) ?? 0);
    }

    if (Helpers.isOrder(order?.orderHeader.operation?.id)) {
      return productsLength > 0
          ? 'Pedido $orderId ($productsLength)'
          : 'Pedido $orderId';
    } else {
      return productsLength > 0
          ? 'Orçamento $orderId ($productsLength)'
          : 'Orçamento $orderId';
    }
  }

  bool get hasOrderInfoLoaded =>
      _orderInfo != null &&
      _orderInfo!.companies.isNotEmpty &&
      _orderInfo!.negotiations.isNotEmpty &&
      _orderInfo!.operations.isNotEmpty &&
      _orderInfo!.outputTypes.isNotEmpty &&
      _orderInfo!.shippingOptions.isNotEmpty &&
      _orderInfo!.shippingTypes.isNotEmpty;

  @Deprecated('Use hasOrderInfoLoaded instead')
  bool get hasOrderHeaderInfoLoaded => false;
  bool get hasClearances => _clearances.isNotEmpty;

  List<ShippingCompany> get shippingCompanies => _shippingCompanies;

  List<ShippingOption> get shippingOptions =>
      _orderInfo?.shippingOptions ?? <ShippingOption>[];
  List<ShippingType> get shippingTypes =>
      _orderInfo?.shippingTypes ?? <ShippingType>[];
  List<Negotiation> get negotiations =>
      _orderInfo?.negotiations ?? <Negotiation>[];
  List<Operation> get operations => _orderInfo?.operations ?? <Operation>[];
  List<OutputType> get outputTypes => _orderInfo?.outputTypes ?? <OutputType>[];
  List<Company> get companies => _orderInfo?.companies ?? <Company>[];

  ScrollController get scrollController => _scrollController;
  GlobalKey<FormState> get shippingFormKey => _shippingFormKey;
  GlobalKey<FormState> get userFormKey => _userFormKey;
  TextEditingController get shippingCompanySearchController =>
      _shippingCompanySearchController;
  TextEditingController get shippingPriceController => _shippingPriceController;
  TextEditingController get subNegotiationSearchController =>
      _subNegotiationSearchController;
  TextEditingController get internalObservationController =>
      _internalObservationController;
  TextEditingController get observationController => _observationController;
  DraggableScrollableController get draggableScrollableSheetController =>
      _draggableScrollableSheetController;
  FocusNode get shippingPriceFocusNode => _shippingPriceFocusNode;

  List<Map<OrderItem, int>> get filteredItems {
    final items = _order!.items;
    final filteredItems = <Map<OrderItem, int>>[];

    for (OrderItem item in items) {
      final itemIndex = filteredItems.indexWhere(
        (element) =>
            element.keys.first.product.id == item.product.id &&
            element.keys.first.sequence == item.sequence,
      );

      if (itemIndex == -1) {
        filteredItems.add({item: 1});
      } else {
        filteredItems[itemIndex].update(
          item,
          (value) => value + 1,
        );
      }
    }

    //sort by quantity
    filteredItems.sort(
      (a, b) => b.values.first.compareTo(a.values.first),
    );

    return filteredItems;
  }

  List<SubNegotiation> get subNegotiations {
    final negotiations =
        _orderInfo != null ? _orderInfo!.negotiations : <Negotiation>[];
    final subNegotiations = <SubNegotiation>[];

    for (Negotiation negotiation in negotiations) {
      final subNegotiation = negotiation.subNegotiationDescription;
      final subNegotiationId = negotiation.subNegotiationId;

      final subNegotiationIndex = subNegotiations.indexWhere(
        (element) => element.subNegotiationId == subNegotiationId,
      );

      if (subNegotiationIndex == -1) {
        subNegotiations.add(
          SubNegotiation(
            subNegotiationId: subNegotiationId,
            description: subNegotiation,
            negotiations: negotiations
                .where(
                  (element) => element.subNegotiationId == subNegotiationId,
                )
                .toList(),
          ),
        );
      }
    }

    return subNegotiations;
  }

  bool get hasItems => _order?.items.isNotEmpty ?? false;

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }

  bool enableToConfirmB2bConditions() {
    if (!(getIt<MenuCubit>().user?.profile?.isB2B ?? false)) {
      return true;
    }
    if (orderStage != OrderWalletStage.payment) {
      return true;
    }

    return !(order?.orderHeader.isInProgress ?? true);
  }

  void emitWarningToConfirmOrderWithoutPayment() {
    emit(
      OrderWalletWarning(
        title: 'Alerta!',
        message: 'Selecione pagamento para confirmar o pedido',
      ),
    );
  }

  void changeStage(int stepIndex, {bool loadOrder = true}) async {
    if (state is OrderWalletLoading) {
      return;
    }

    emit(OrderWalletLoading(
      oldStage: orderStage,
    ));

    if (!(await validToNextStepperB2b(stepIndex))) {
      emit(
        OrderWalletLoaded(
          order: _order!,
          orderStage: orderStage,
        ),
      );
      return;
    }

    _stepperIndex = stepIndex;
    await updateOrderStage(
      stage: stagesFiltered[stepIndex].stage,
      shouldLoadOrder: loadOrder,
    );
    if (_order != null) {
      emit(
        OrderWalletLoaded(
          order: _order!,
          orderStage: orderStage,
        ),
      );
    } else {
      emit(OrderWalletInitial());
    }
  }

  Future<bool> validToNextStepperB2b(int stepIndex) async {
    if (getIt<MenuCubit>().user?.profile?.isB2B ?? false) {
      final shippingCubit = getIt<OrderShippingCubit>();

      if (orderStage == OrderWalletStage.items) {
        if (!hasItems && stepIndex > OrderWalletStage.items.filteredIndex) {
          if (activeOrder?.id == order?.orderHeader.id) {
            if (orderStage.filteredIndex >
                OrderWalletStage.items.filteredIndex) {
              _stepperIndex = OrderWalletStage.items.filteredIndex;
              await updateOrderStage(
                stage: stagesFiltered[stepIndex].stage,
                shouldLoadOrder: false,
              );
            }
            emit(
              OrderWalletWarning(
                title: 'Alerta!',
                message: 'Adicione items ao carrinho para prosseguir',
              ),
            );
            return false;
          }
        }

        if (stepIndex > OrderWalletStage.shipping.filteredIndex) {
          if (activeOrder?.id == order?.orderHeader.id) {
            final pickup = shippingCubit.pickupStoreSelected;
            final selectedShipping = shippingCubit.selectSimulateOrderShipping;

            final shouldWarn = pickup == null ||
                (pickup == TypeShipping.delivery &&
                    (selectedShipping == null ||
                        !shippingCubit.isSelectShipping(selectedShipping)));

            if (shouldWarn) {
              emit(
                OrderWalletWarning(
                  title: 'Alerta!',
                  message: 'Selecione frete para prosseguir',
                ),
              );
              return false;
            }
          }
        }
      }

      if (orderStage == OrderWalletStage.shipping) {
        if (stepIndex > OrderWalletStage.shipping.filteredIndex) {
          final shippingCubit = getIt<OrderShippingCubit>();

          if (activeOrder?.id == order?.orderHeader.id) {
            final pickup = shippingCubit.pickupStoreSelected;
            final selectedShipping = shippingCubit.selectSimulateOrderShipping;

            final shouldWarn = pickup == null ||
                (pickup == TypeShipping.delivery &&
                    (selectedShipping == null ||
                        !shippingCubit.isSelectShipping(selectedShipping)));

            if (shouldWarn) {
              emit(
                OrderWalletWarning(
                  title: 'Alerta!',
                  message: 'Selecione frete para prosseguir',
                ),
              );
              return false;
            }
          }
        }
      }
    }
    return true;
  }

  void nextStage() async {
    emit(OrderWalletLoading(
      oldStage: orderStage,
    ));

    if (_stepperIndex == stagesFiltered.length) {
      return;
    }

    if (!(await validToNextStepperB2b(_stepperIndex + 1))) {
      emit(
        OrderWalletLoaded(
          order: _order!,
          orderStage: orderStage,
        ),
      );
      return;
    }

    _stepperIndex++;
    await updateOrderStage(stage: stagesFiltered[_stepperIndex].stage);
  }

  void toggleEditing({required bool shouldToggle}) {
    emit(OrderWalletLoading(
      oldStage: orderStage,
    ));

    if (_shippingPriceFocusNode.hasFocus && !shouldToggle) {
      _shippingPriceFocusNode.unfocus();
    }

    _isEditing = shouldToggle;
    emit(OrderWalletLoaded(
      order: _order!,
      orderStage: orderStage,
    ));
  }

  void toggleError({required bool shouldToggle}) {
    emit(OrderWalletLoading(
      oldStage: orderStage,
    ));
    _isShowingError = shouldToggle;

    if (_order != null) {
      emit(OrderWalletLoaded(
        order: _order!,
        orderStage: orderStage,
      ));
    } else {
      emit(OrderWalletInitial());
    }
  }

  void toggleForceOrdersRefresh({required bool shouldToggle}) {
    emit(OrderWalletLoading(
      oldStage: orderStage,
    ));
    _forceOrdersRefresh = shouldToggle;

    if (_order != null) {
      emit(OrderWalletLoaded(
        order: _order!,
        orderStage: orderStage,
      ));
    } else {
      emit(OrderWalletInitial());
    }
  }

  Future<void> loadOrder({
    int? orderId,
    bool refresh = false,
    bool searchClearances = true,
    bool loadOrderInfo = false,
    Order? newOrder,
  }) async {
    if ((getIt<MenuCubit>().user?.profile?.isB2B ?? false)) {
      await loadB2BOrder(
        orderId: orderId,
        refresh: refresh,
      );
    } else {
      await loadSellerOrder(
        orderId: orderId,
        refresh: refresh,
        searchClearances: searchClearances,
        loadOrderInfo: loadOrderInfo,
        newOrder: newOrder,
      );
    }
  }

  Future<void> loadSellerOrder({
    int? orderId,
    bool refresh = false,
    bool searchClearances = true,
    bool loadOrderInfo = false,
    Order? newOrder,
  }) async {
    emit(OrderWalletLoading(
      oldStage: orderStage,
      isRefreshing: refresh,
    ));

    if (orderId == null && activeOrder == null) {
      emit(OrderWalletInitial());
      return;
    }

    late final Order order;

    if (newOrder != null) {
      order = newOrder;
      _order = order;
    } else {
      final orderResult = await _getOrder(
        GetOrderParams(
          id: activeOrder!.id,
          companyId: cachedCompany!.id.toInt(),
          pricingTableId: pricingTable!.id.toInt(),
        ),
      );
      orderResult.fold(
        (failure) {
          emit(
            OrderWalletError(
              title: Helpers.mapFailureToTitle(failure),
              message: Helpers.mapFailureToMessage(failure),
              oldStage: orderStage,
            ),
          );
          deleteOrder();
        },
        (loadedOrder) async {
          order = loadedOrder;
          _order = order;
        },
      );
    }

    if (newOrder == null) {
      if (_order?.orderHeader.isOrder ?? false) {
        if (!(getIt<MenuCubit>().user?.profile?.isB2B ?? false) &&
            (_order!.orderHeader.isInProgress ||
                _order!.orderHeader.isPaid ||
                _order!.orderHeader.isPaymentFailed ||
                _order!.orderHeader.isPendingPayment ||
                _order!.orderHeader.isPaymentFailed)) {
          await _hasPaymentAvailable();
        }

        if (_order!.orderHeader.isInProgress &&
            orderStage == OrderWalletStage.payment) {
          await _loadPaymentData();
        }
      }

      if (!(user?.profile?.isB2B ?? true) &&
          orderStage == OrderWalletStage.header) {
        await _loadCustomerIndicators();
        await _loadCustomerGraphIndicators();
      }
      if (searchClearances && !(user?.profile?.isB2B ?? true)) {
        if (orderId != null ||
            (activeOrder != null && activeOrder?.id != null)) {
          await searchClearancesByOrderId(
            orderId: orderId ?? activeOrder!.id,
          );
        }
      }
    }

    if (_order!.orderHeader.internalObservation != null) {
      _order!.orderHeader.internalObservation =
          _order!.orderHeader.internalObservation;
    }

    if (_order!.orderHeader.observation != null) {
      _order!.orderHeader.observation = _order!.orderHeader.observation;
    }

    if (_order!.orderHeader.orderShipping?.price != null) {
      _shippingPriceController.text =
          'R\$ ${_order!.orderHeader.orderShipping!.price!.toStringAsFixed(2).replaceAll('.', ',')}';
    }

    if (cachedCompany?.id != order.orderHeader.stockCompany?.id) {
      getIt<CompanySelectorCubit>()
          .selectCompany(company: order.orderHeader.stockCompany);
    }

    if (loadOrderInfo && !(user?.profile?.isB2B ?? true)) {
      final orderInfoResult = await _getOrderInfo(
        GetOrderInfoParams(
          operationTypeId: _order!.orderHeader.operation!.id,
        ),
      );

      orderInfoResult.fold((failure) {
        emit(
          OrderWalletError(
            title: Helpers.mapFailureToTitle(failure),
            message: Helpers.mapFailureToMessage(failure),
            oldStage: orderStage,
          ),
        );
      }, (orderInfo) {
        _orderInfo = orderInfo;
      });
    }

    log('Order items discounts: ${_order!.items.map((e) => 'R\$${e.discountValue} - ${e.discountPercentage}%').toList()}');
    _oldCustomerId = activeOrder?.customerId;
    updateActiveOrder();
    emit(
      OrderWalletLoaded(
        order: _order!,
        orderStage: orderStage,
      ),
    );
  }

  Future<void> loadB2BOrder({
    int? orderId,
    bool refresh = false,
    Order? newOrder,
  }) async {
    emit(OrderWalletLoading(
      oldStage: orderStage,
      isRefreshing: refresh,
    ));

    if (orderId == null && activeOrder == null) {
      emit(OrderWalletInitial());
      return;
    }

    if (newOrder != null) {
      _order = order;
    } else {
      final orderResult = await _getOrder(
        GetOrderParams(
          id: activeOrder!.id,
          companyId: cachedCompany!.id.toInt(),
          pricingTableId: pricingTable!.id.toInt(),
        ),
      );

      orderResult.fold(
        (failure) {
          emit(
            OrderWalletError(
              title: Helpers.mapFailureToTitle(failure),
              message: Helpers.mapFailureToMessage(failure),
              oldStage: orderStage,
            ),
          );
          deleteOrder();
          return;
        },
        (order) async {
          _order = order;
        },
      );
    }

    if (cachedCompany?.id != _order?.orderHeader.stockCompany?.id) {
      getIt<CompanySelectorCubit>()
          .selectCompany(company: _order?.orderHeader.stockCompany);
    }

    if (_order!.orderHeader.isInProgress &&
        orderStage == OrderWalletStage.payment) {
      await _loadPaymentData();
    }

    log('Order items discounts: ${_order!.items.map((e) => 'R\$${e.discountValue} - ${e.discountPercentage}%').toList()}');
    _oldCustomerId = activeOrder?.customerId;
    updateActiveOrder();

    emit(
      OrderWalletLoaded(
        order: _order!,
        orderStage: orderStage,
      ),
    );
  }

  Future<void> loadOrderInfo() async {
    emit(OrderWalletLoading(
      oldStage: orderStage,
    ));

    if (hasOrderInfoLoaded) {
      emit(OrderWalletLoaded(
        order: _order!,
        orderStage: orderStage,
      ));
      return;
    }

    _order?.orderHeader.origin = const Origin(
      id: 1010101,
      description: 'DUPLICATAS',
      active: true,
    );

    final orderInfoResult = await _getOrderInfo(
      GetOrderInfoParams(
        operationTypeId: _order!.orderHeader.operation!.id,
      ),
    );

    orderInfoResult.fold((failure) {
      emit(
        OrderWalletError(
          title: Helpers.mapFailureToTitle(failure),
          message: Helpers.mapFailureToMessage(failure),
          oldStage: orderStage,
        ),
      );
    }, (orderInfo) {
      _orderInfo = orderInfo;
    });

    if (orderInfoResult.isLeft()) {
      return;
    }

    if (orderStage == OrderWalletStage.result) {
      await searchClearancesByOrderId(orderId: activeOrder!.id);
    }

    if (_orderInfo != null) {
      emit(
        OrderWalletLoaded(
          order: _order!,
          orderStage: orderStage,
        ),
      );
    }
  }

  Future<void> onCompanySearchChanged(String searchTerm) async {
    emit(OrderWalletLoading(
      oldStage: orderStage,
    ));
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      if (searchTerm.isEmpty) {
        emit(OrderWalletLoaded(
          order: _order!,
          orderStage: orderStage,
        ));
        return;
      }

      await searchShippingCompanies(searchTerm: searchTerm);
    });
  }

  Future<void> searchShippingCompanies({required String searchTerm}) async {
    final searchShippingCompaniesResult = await _getShippingCompanies(
      GetShippingCompaniesParams(searchTerm: searchTerm),
    );

    searchShippingCompaniesResult.fold((failure) {
      emit(OrderWalletError(
        title: Helpers.mapFailureToTitle(failure),
        message: Helpers.mapFailureToMessage(failure),
        oldStage: orderStage,
      ));
    }, (searchShippingCompaniesResult) {
      _shippingCompanies.clear();
      _shippingCompanies.addAll(searchShippingCompaniesResult);
      emit(OrderWalletLoaded(
        order: _order!,
        orderStage: orderStage,
      ));
    });
  }

  Future<void> clearShippingOptions() async {
    emit(OrderWalletLoading(
      oldStage: orderStage,
    ));
    _order!.orderHeader.orderShipping = null;

    await updateOrderHeader();
  }

  Future<void> selectShippingCompany(
      {required ShippingCompany shippingCompany}) async {
    emit(OrderWalletLoading(
      oldStage: orderStage,
    ));

    _order!.orderHeader.orderShipping!.shippingCompany = shippingCompany;

    await updateOrderHeader();
  }

  Future<void> selectShippingOption(
      {required ShippingOption shippingOption}) async {
    emit(OrderWalletLoading(
      oldStage: orderStage,
    ));

    _order!.orderHeader.orderShipping!.shippingOption = shippingOption;

    await updateOrderHeader();
  }

  Future<void> selectShippingType({required ShippingType shippingType}) async {
    emit(OrderWalletLoading(
      oldStage: orderStage,
    ));

    _order!.orderHeader.orderShipping!.shippingType = shippingType;

    await updateOrderHeader();
  }

  Future<void> setShippingPrice({
    required double shippingPrice,
    bool toggleDraggableScrollableSheet = true,
  }) async {
    emit(OrderWalletLoading(
      oldStage: orderStage,
    ));

    _order!.orderHeader.orderShipping!.price = shippingPrice;

    await updateOrderHeader();

    await loadOrder(
      orderId: activeOrder!.id,
      searchClearances: false,
    );

    toggleEditing(shouldToggle: false);

    if (toggleDraggableScrollableSheet) {
      await Future.delayed(const Duration(milliseconds: 200));

      _draggableScrollableSheetController
          .animateTo(
        0.23,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      )
          .then((value) async {
        await Future.delayed(const Duration(seconds: 2));
        _draggableScrollableSheetController.animateTo(
          0.157,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      });
    }
  }

  Future<void> setInternalObservation(
      {required String internalObservation}) async {
    emit(OrderWalletLoading(
      oldStage: orderStage,
    ));

    _order!.orderHeader.internalObservation = internalObservation;
    _internalObservationController.text = internalObservation;

    await updateOrderHeader();
  }

  Future<void> setOperation({required Operation operation}) async {
    emit(OrderWalletLoading(
      oldStage: orderStage,
    ));

    _order!.orderHeader.operation = operation;

    await updateOrderHeader();
  }

  Future<void> setObservation({required String observation}) async {
    emit(OrderWalletLoading(
      oldStage: orderStage,
    ));

    _order!.orderHeader.observation = observation;
    _observationController.text = observation;

    await updateOrderHeader();
  }

  Future<void> selectNegotiation({required Negotiation negotiation}) async {
    emit(OrderWalletLoading(
      oldStage: orderStage,
      showLoading: false,
    ));

    _order!.orderHeader.negotiation = negotiation;

    await updateOrderHeader();
  }

  Future<void> setCustomer() async {
    emit(OrderWalletLoading(
      oldStage: orderStage,
    ));

    if (customer == null) {
      emit(OrderWalletError(
        title: 'Atenção',
        message: 'Cliente não encontrado.',
        oldStage: orderStage,
      ));
      return;
    }

    _order!.orderHeader.customer = customer;

    _loadCustomerGraphIndicators();
    _loadCustomerIndicators();

    await updateOrderHeader();
  }

  Future<void> setOutputType({required OutputType outputType}) async {
    emit(OrderWalletLoading(
      oldStage: orderStage,
    ));

    _order!.orderHeader.outputType = outputType;

    await updateOrderHeader();
  }

  Future<void> setStockCompany(
      {required Company stockCompany, bool updateSelector = true}) async {
    emit(OrderWalletLoading(
      oldStage: orderStage,
    ));

    _order!.orderHeader.stockCompany = stockCompany;

    if (updateSelector) {
      await getIt<CompanySelectorCubit>().selectCompany(company: stockCompany);
    }
    await updateOrderHeader();
  }

  Future<void> updateStockCompany({
    required Company stockCompany,
    bool loadOrderIfNecessary = false,
  }) async {
    emit(OrderWalletLoading(
      oldStage: orderStage,
    ));

    if (loadOrderIfNecessary) {
      await loadOrder(
        orderId: activeOrder!.id,
      );
    }

    _order!.orderHeader.stockCompany = stockCompany;

    await updateOrderHeader();

    await loadOrder(
      orderId: activeOrder!.id,
    );
    emit(OrderWalletLoaded(
      order: _order!,
      orderStage: orderStage,
    ));
  }

  void editSelectedProduct({required Product product, required int quantity}) {
    _selectedProduct = {product: quantity};
    emit(OrderWalletLoading(
      oldStage: orderStage,
    ));
    emit(OrderWalletLoaded(
      order: _order!,
      orderStage: orderStage,
      selectedProduct: _selectedProduct,
    ));
  }

  void addSelectedProductQuantity() async {
    emit(OrderWalletLoading(
      oldStage: orderStage,
    ));
    _selectedProduct!.update(
      _selectedProduct!.keys.first,
      (value) => value + 1,
    );

    emit(OrderWalletLoaded(
      order: _order!,
      orderStage: orderStage,
      selectedProduct: _selectedProduct,
    ));
  }

  void removeSelectedItem({required int sequence}) {
    emit(OrderWalletLoading(
      oldStage: orderStage,
    ));
    // filteredItems.removeWhere(
    //   (element) => element.keys.first.sequence == sequence,
    // );
    // _order!.items.removeWhere((element) => element.sequence == sequence);
    emit(OrderWalletLoaded(
      order: _order!,
      orderStage: orderStage,
      selectedProduct: _selectedProduct,
    ));
  }

  void removeOrderItem({
    bool removeProduct = false,
    required int sequence,
  }) async {
    if (!removeProduct) {
      emit(OrderWalletWarning(
        title: 'Atenção',
        message: 'Você deseja remover este produto do orçamento?',
      ));
      emit(OrderWalletLoaded(
        order: _order!,
        orderStage: orderStage,
        selectedProduct: _selectedProduct,
      ));
      return;
    }

    //updates the list
    removeSelectedItem(sequence: sequence);

    emit(OrderWalletLoading(
      oldStage: orderStage,
    ));

    final deleteOrderItemResult = await _deleteOrderItem(
      DeleteOrderItemParams(
        orderId: activeOrder!.id,
        sequence: sequence,
      ),
    );

    deleteOrderItemResult.fold((failure) {
      emit(OrderWalletError(
        title: Helpers.mapFailureToTitle(failure),
        message: Helpers.mapFailureToMessage(failure),
        oldStage: orderStage,
      ));
    }, (deleteOrderItemResult) async {
      await loadOrder(
        orderId: activeOrder!.id,
      );
    });
  }

  Future<void> removeOrder({Function? onDelete}) async {
    emit(OrderWalletLoading(
      oldStage: orderStage,
    ));

    if (_order?.orderHeader.id == null ||
        _order?.orderHeader.operation?.id == null) {
      emit(
        OrderWalletError(
          title: 'Atenção',
          message: 'Pedido não encontrado.',
          oldStage: orderStage,
        ),
      );
      return;
    }

    final deleteResult = await _deleteOrder(
      DeleteOrderParams(
        orderId: _order!.orderHeader.id!.toInt(),
        operationType: _order!.orderHeader.operation!.id.toInt(),
      ),
    );

    await deleteResult.fold((failure) {
      emit(OrderWalletError(
        title: Helpers.mapFailureToTitle(failure),
        message: Helpers.mapFailureToMessage(failure),
        oldStage: orderStage,
      ));
    }, (deleteResult) async {
      await clearOrder(confirm: true);

      if (onDelete != null) {
        onDelete();
      }
      emit(OrderWalletInitial());
    });
  }

  Future<void> updateOrderStage({
    required OrderWalletStage stage,
    bool shouldDelete = false,
    bool shouldLoadOrder = true,
  }) async {
    emit(OrderWalletLoading(
      oldStage: orderStage,
    ));
    log('Changing stage to ${stage.name}');

    final updateOrderStageResult = await _updateOrderStage(
      UpdateOrderStageParams(stage: stage),
    );

    updateOrderStageResult.fold((failure) {
      emit(OrderWalletError(
          title: Helpers.mapFailureToTitle(failure),
          message: Helpers.mapFailureToMessage(failure),
          oldStage: orderStage));
    }, (updateOrderStageResult) async {
      if (shouldDelete) {
        return;
      }

      if (shouldLoadOrder) {
        await loadOrder(
          orderId: activeOrder!.id,
          searchClearances: stage == OrderWalletStage.result,
        );
      }

      if (_order == null) {
        emit(
          OrderWalletLoading(
            oldStage: orderStage,
          ),
        );
        return;
      }

      emit(OrderWalletLoaded(
        order: _order!,
        orderStage: stage,
      ));
    });
  }

  Future<void> updateOrderHeader({String? status}) async {
    emit(OrderWalletLoading(
      oldStage: orderStage,
    ));

    if (!(getIt<MenuCubit>().user?.profile?.isB2B ?? false)) {
      await searchClearancesByOrderId(orderId: activeOrder!.id);
    }

    final upsertOrderHeaderResult = await _upsertOrderHeader(
      UpsertOrderHeaderParams(
        orderHeader: _order!.orderHeader,
        status: status,
        stage: orderStage,
      ),
    );

    upsertOrderHeaderResult.fold((failure) async {
      await loadOrder(
        orderId: activeOrder!.id,
      );
      emit(OrderWalletError(
        title: Helpers.mapFailureToTitle(failure),
        message: Helpers.mapFailureToMessage(failure),
        oldStage: orderStage,
      ));
    }, (upsertOrderHeaderResult) async {
      if (status != null && status == 'C') {
        await clearOrder(confirm: true);
        return;
      }

      updateActiveOrder();

      if (hasClearances) {
        emit(OrderWalletError(
          title: 'Atenção',
          message: 'Este pedido possui liberações pendentes',
          oldStage: orderStage,
        ));
        return;
      }

      emit(OrderWalletLoaded(
        order: _order!,
        orderStage: orderStage,
      ));
    });
  }

  Future<void> updateOrderItem({required OrderItem item}) async {
    emit(OrderWalletLoading(
      oldStage: orderStage,
    ));

    final upsertOrderItemResult = await _upsertOrderItem(
      UpsertOrderItemParams(
        orderItem: item,
        status: _order?.orderHeader.status,
      ),
    );

    upsertOrderItemResult.fold((failure) async {
      if (Helpers.mapFailureToMessage(failure).contains('ORA')) {
        emit(
          OrderWalletItemWarning(
            title: 'Erro ao adicionar item ao pedido',
            message: Helpers.mapFailureToMessage(failure),
            isException: true,
          ),
        );
        return;
      }

      emit(OrderWalletError(
        title: Helpers.mapFailureToTitle(failure),
        message: Helpers.mapFailureToMessage(failure),
        oldStage: orderStage,
      ));
    }, (upsertOrderItemResult) async {
      upsertOrderItemResult.fold((clearances) {
        emit(OrderWalletItemWarning(
          title: 'Atenção',
          message: 'Este item possui liberações pendentes',
          clearances: clearances,
        ));
      }, (success) async {});

      await loadOrder(
        orderId: activeOrder!.id,
      );

      await getIt<OrderShippingCubit>().setSimulateSelected(
        simulateShipping: null,
        isReselectShipping: true,
      );
    });

    emit(OrderWalletLoaded(
      order: _order!,
      orderStage: orderStage,
    ));
  }

  Future<void> confirmOrder() async {
    emit(OrderWalletLoading(
      oldStage: orderStage,
    ));

    await searchClearancesByOrderId(orderId: activeOrder!.id);

    if (hasClearances) {
      emit(OrderWalletError(
        title: 'Atenção',
        message: 'Este pedido possui liberações pendentes',
        oldStage: orderStage,
      ));
      return;
    }

    final confirmOrderResult = await _confirmOrder(
      ConfirmOrderParams(
        orderId: activeOrder!.id,
      ),
    );

    confirmOrderResult.fold((failure) async {
      await loadOrder(
        orderId: activeOrder!.id,
      );
      emit(OrderWalletError(
        title: Helpers.mapFailureToTitle(failure),
        message: Helpers.mapFailureToMessage(failure),
        oldStage: orderStage,
      ));
    }, (confirmOrderResult) async {
      clearOrder(confirm: true, warning: confirmOrderResult.warning);
    });

    emit(OrderWalletLoaded(
      order: _order!,
      orderStage: orderStage,
    ));
  }

  Future<void> clearOrder(
      {bool confirm = false, String? warning, Function()? onCleared}) async {
    emit(OrderWalletLoading(
      oldStage: orderStage,
    ));

    await _deleteActiveOrder(NoParams());

    _clearFields();

    await updateOrderStage(
      stage: OrderWalletStage.items,
      shouldDelete: true,
      shouldLoadOrder: false,
    );

    if (confirm) {
      if (user?.profile?.isB2B ?? false) {
        final remoteConfigDefaultOrderHeader =
            await getIt<OrderHeaderCubit>().getBaseB2BOrderHeader();
        final result = await _initiateExternalUserOrder(
          InitiateExternalUserOrderParams(
            negotiationCompanyId:
                remoteConfigDefaultOrderHeader.negotiation!.negotiationId,
            operationTypeId: remoteConfigDefaultOrderHeader.operation!.id,
            sellerId: user!.sellerId!,
            companyId: cachedCompany!.id,
            customerId: user!.customer!.id,
            pricingTableId: pricingTable!.id,
            resultCenterId: user!.resultCenter!.id!,
          ),
        );

        await result.fold((l) {
          emit(OrderWalletError(
            title: 'Atenção',
            message: 'Erro ao iniciar pedido',
            oldStage: orderStage,
          ));
        }, (r) async {
          await _saveActiveOrder(
            SaveActiveOrderParams(
              activeOrder: ActiveOrder.now(
                id: r.id,
                customerId: user?.customer?.id,
                corporativeName: order?.orderHeader.customer?.corporateName,
                negotiation: order?.orderHeader.negotiation,
                operationTypeId: r.operationTypeId,
              ),
            ),
          );
          await loadOrder(
            orderId: r.id,
            loadOrderInfo: true,
            refresh: true,
            searchClearances: true,
          );
        });
      }
      emit(OrderWalletConfirmed(
        orderStage: orderStage,
        warning: warning,
      ));
    } else {
      emit(OrderWalletInitial());
    }
    getIt<OrdersCubit>()
      ..resetPageAndOrders()
      ..loadOrders();

    getIt<NegotiationCubit>().updateNegotiationIndicator(
      toggleState: true,
    );

    if (onCleared != null) {
      onCleared();
    }
    emit(OrderWalletLoaded(
      order: _order!,
      orderStage: orderStage,
    ));
  }

  Future<void> deleteOrder() async {
    emit(OrderWalletLoading(
      oldStage: orderStage,
    ));

    _order = null;

    await updateOrderStage(stage: OrderWalletStage.items, shouldDelete: true);

    final deleteActiveOrderResult = await _deleteActiveOrder(NoParams());

    deleteActiveOrderResult.fold(
      (failure) {
        emit(OrderWalletError(
          title: Helpers.mapFailureToTitle(failure),
          message: Helpers.mapFailureToMessage(failure),
          oldStage: orderStage,
        ));
      },
      (deleteActiveOrderResult) {
        getIt<NegotiationCubit>().updateNegotiationIndicator(
          toggleState: true,
        );
      },
    );
    emit(OrderWalletInitial());
  }

  Future<void> searchClearancesByOrderId({required int orderId}) async {
    final getClearancesByOrderIdResult = await _getClearancesByOrderId(
      GetClearancesByOrderIdParams(orderId: orderId),
    );

    getClearancesByOrderIdResult.fold((failure) {
      emit(OrderWalletError(
        title: Helpers.mapFailureToTitle(failure),
        message: Helpers.mapFailureToMessage(failure),
        oldStage: orderStage,
      ));
    }, (getClearancesByOrderIdResult) {
      _clearances.clear();
      _clearances.addAll(getClearancesByOrderIdResult);
    });
  }

  Future<Order?> getOrder({required int orderId}) async {
    final getOrderResult = await _getOrder(
      GetOrderParams(
        id: orderId,
        companyId: cachedCompany!.id.toInt(),
        pricingTableId: pricingTable!.id.toInt(),
      ),
    );

    getOrderResult.fold(
      (failure) {
        emit(
          OrderWalletError(
            title: Helpers.mapFailureToTitle(failure),
            message: Helpers.mapFailureToMessage(failure),
            oldStage: orderStage,
          ),
        );
      },
      (order) {
        _order = order;
      },
    );

    return _order;
  }

  Future<void> _loadCustomerGraphIndicators() async {
    _customerGraphIndicators = null;
    final getIndicatorsResult = await _getCustomerGraphIndicators(
      GetCustomerGraphIndicatorsParams(
        customerId: _order!.orderHeader.customer!.id.toString(),
      ),
    );

    getIndicatorsResult.fold(
      (failure) {
        emit(
          OrderWalletError(
            title: Helpers.mapFailureToTitle(failure),
            message: Helpers.mapFailureToMessage(failure),
            oldStage: orderStage,
          ),
        );
      },
      (indicator) {
        _customerGraphIndicators = indicator;
      },
    );
  }

  Future<CustomerDebitFinance?> searchCustomerHasDebit({
    String? customerId,
  }) async {
    final customerIdHeader = order?.orderHeader.customer?.id;

    if (customerId != null ||
        (_hasDebitFinance == null && customerIdHeader != _oldCustomerId)) {
      final resultCustomerDebit = await getIt<GetCustomerDebitFinance>()(
        GetCustomerDebitFinanceParams(
          customerId: customerId ?? (customerIdHeader ?? '').toString(),
        ),
      );

      resultCustomerDebit.fold(
        (failure) {
          log('Error on search debit customer; Function: searchCustomerHasDebit');
        },
        (debit) {
          _hasDebitFinance = debit;
        },
      );
    }

    return _hasDebitFinance;
  }

  Future<void> _loadCustomerIndicators() async {
    _customerIndicators = null;
    final getIndicatorsResult = await _getCustomerIndicators(
      GetCustomerIndicatorsParams(
        customerId: _order!.orderHeader.customer!.id.toString(),
      ),
    );

    getIndicatorsResult.fold(
      (failure) {
        emit(
          OrderWalletError(
            title: Helpers.mapFailureToTitle(failure),
            message: Helpers.mapFailureToMessage(failure),
            oldStage: orderStage,
          ),
        );
      },
      (indicator) {
        _customerIndicators = indicator;
      },
    );
  }

  Future<void> updateActiveOrder() async {
    emit(OrderWalletLoading(
      oldStage: orderStage,
    ));

    final saveActiveOrderResult = await _saveActiveOrder(
      SaveActiveOrderParams(
        activeOrder: ActiveOrder.now(
          id: _order!.orderHeader.id!.toInt(),
          customerId: _order!.orderHeader.customer!.id,
          corporativeName: _order!.orderHeader.customer!.corporateName,
          negotiation: _order!.orderHeader.negotiation,
          operationTypeId: _order!.orderHeader.operation!.id,
        ),
      ),
    );

    saveActiveOrderResult.fold((failure) {
      emit(OrderWalletError(
        title: Helpers.mapFailureToTitle(failure),
        message: Helpers.mapFailureToMessage(failure),
        oldStage: orderStage,
      ));
    }, (saveActiveOrderResult) {
      getIt<NegotiationCubit>().updateNegotiationIndicator(toggleState: true);
    });

    emit(OrderWalletLoaded(
      order: _order!,
      orderStage: orderStage,
    ));
  }

  Future<void> onRequestOpenPaymentUrl(String url) async {
    if (kIsWeb) {
      html.window.open(url, '_blank');
    } else {
      getIt<GoRouter>().pushNamed(
        AppRoutes.genericWebView.name,
        extra: {
          'url': url,
          'showTopBar': false,
        },
      );
    }
  }

  Future<void> _hasPaymentAvailable() async {
    _hasAvailablePayments = await PaymentsSelectPage.hasPaymentAvailable(
      storeId: _order?.orderHeader.company?.id.toInt() ?? 0,
      orderId: _order?.orderHeader.id.toString(),
    );

    if (!_hasAvailablePayments &&
        orderStage == OrderWalletStage.payment &&
        !((getIt<MenuCubit>().user?.profile?.isB2B ?? true))) {
      changeStage(OrderWalletStage.items.filteredIndex, loadOrder: false);
    }
  }

  Future<void> sharePdfBoletoPDF(String urlDownload) async {
    final result = await _getBoletoPdf(
      GetBoletoPdfParams(
        urlDownload: urlDownload,
        orderId:
            (_order?.orderHeader.id ?? DateTime.now().microsecondsSinceEpoch)
                .toInt(),
      ),
    );

    result.fold(
      (failure) => emit(
        OrderWalletError(
          title: Helpers.mapFailureToTitle(failure),
          message: Helpers.mapFailureToMessage(failure),
          oldStage: orderStage,
        ),
      ),
      (pdf) async {
        Helpers.sharePdf(
          dataPdf: pdf,
          fileName:
              "boleto_${(_order?.orderHeader.id ?? DateTime.now().microsecondsSinceEpoch).toInt()}.pdf",
        );
      },
    );
  }

  Future<Address?> searchAddressStockCompany() async {
    final cubitCustomer = getIt<CustomerCreatorCubit>();

    final addressSearch = cubitCustomer.searchAddressByPostalCode(
      postalCode: order?.orderHeader.stockCompany?.cepAddress ?? '',
    );

    return addressSearch;
  }

  Future<void> _loadPaymentData({bool loading = false}) async {
    if (loading) {
      emit(OrderWalletLoading(
        oldStage: orderStage,
      ));
    }

    if (_paymentSafeLinkEntryModel != null &&
        (_paymentSafeLinkEntryModel?.orderId ==
            _order?.orderHeader.id.toString())) {
      emit(OrderWalletLoaded(
        order: _order!,
        orderStage: orderStage,
      ));
      return;
    }

    final List<ItemModel> itemsOrders = [];

    final cubitCustomer = getIt<CustomerCreatorCubit>();

    final postalCodeCustomer =
        _order?.orderHeader.customer?.address?.postalCode;

    customerAddressSearch ??= await cubitCustomer.searchAddressByPostalCode(
      postalCode: postalCodeCustomer ?? '',
    );

    final address = AddressModel(
      zipCode: postalCodeCustomer,
      street: customerAddressSearch?.streetAddress.name,
      number: int.tryParse(_order?.orderHeader.customer?.address?.number ?? ''),
      neighborhood: customerAddressSearch?.neighborhood.name,
      city: customerAddressSearch?.city.name,
    );

    final customer = CustomerModel(
      name: _order?.orderHeader.customer?.name ?? '',
      cpfCnpj: _order?.orderHeader.customer?.document ?? '',
      email: _order?.orderHeader.customer?.email ?? '',
      phone: int.tryParse(
            Helpers.sanitizePhone(_order?.orderHeader.customer?.phone ?? ''),
          ) ??
          0,
    );

    for (final item in _order?.items ?? <OrderItem>[]) {
      itemsOrders.add(
        ItemModel(
          id: int.tryParse(item.product.id) ?? 0,
          name: item.product.name ?? '',
          description: item.product.brand?.description ?? '',
          quantity: item.quantity,
          discount: item.discountValue.toDouble(),
          value: item.price.toDouble(),
        ),
      );
    }

    if (_order!.stValue != null && _order!.stValue! > 0) {
      itemsOrders.add(
        //SUBSTITUIÇÃO
        ItemModel(
          id: Random().nextInt(100),
          name: 'st',
          description: 'Imposto de Substituição Tributária',
          quantity: 1,
          discount: 0,
          value: (_order!.stValue ?? 0).toDouble(),
        ),
      );
    }

    _paymentSafeLinkEntryModel = PaymentSafeLinkEntryModel(
      orderId: _order!.orderHeader.id.toString(),
      totalValue: _order!.totalPrice.toDouble(),
      storeCnpj: _order!.orderHeader.company!.document,
      shippingValue: (_order!.orderHeader.orderShipping?.price ?? 0).toDouble(),
      idStore: _order!.orderHeader.company!.id.toInt(),
      customer: customer,
      address: address,
      items: itemsOrders,
    );

    if (loading) {
      emit(OrderWalletLoaded(
        order: _order!,
        orderStage: orderStage,
      ));
    }
  }

  void onCreateLinkPayment(PaymentType paymentType) async {
    switch (paymentType) {
      case PaymentType.boleto:
        if (getIt<MenuCubit>().user?.profile?.isB2B ?? false) {
          await confirmOrder();
        } else {
          await loadOrder(
            orderId: activeOrder?.id,
            searchClearances: false,
          );
        }
        break;

      case PaymentType.fixPay:
        await loadOrder(
          orderId: activeOrder?.id,
          searchClearances: false,
        );
        break;
      default:
        await loadOrder(
          orderId: activeOrder?.id,
          searchClearances: false,
        );
    }
  }

  void onPaymentPaid() async {
    if (!(_order!.orderHeader.isPaid) &&
        !(_order!.orderHeader.isPendingConfirmation)) {
      await loadOrder(
        orderId: activeOrder?.id,
      );
    }
  }

  void onFailedPayment() async {
    if (order!.orderHeader.isPaymentFailed) {
      await updateOrderHeader(status: 'N');

      await loadOrder(orderId: activeOrder?.id);
    }
  }

  void _clearFields() {
    _order?.items.clear();
    _order?.totalPrice = 0;
    _order?.orderHeader.company = null;
    _order = null;
    _orderInfo = null;
    _stepperIndex = 1;
    _internalObservationController.clear();
    _observationController.clear();
    _shippingPriceController.clear();
    _paymentSafeLinkEntryModel = null;
  }

  void setIsLoading() {
    emit(OrderWalletLoading(
      oldStage: orderStage,
    ));
  }
}
