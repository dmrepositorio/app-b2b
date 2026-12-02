// Dart imports:
import 'dart:async';
import 'dart:developer';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/auth/domain/entities/user.dart';
import 'package:app_jspecas/modules/auth/domain/usecases/get_user.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer.dart';
import 'package:app_jspecas/modules/customer/domain/usecases/delete_customer.dart';
import 'package:app_jspecas/modules/customer/domain/usecases/retrieve_customer.dart';
import 'package:app_jspecas/modules/customer/domain/usecases/save_customer.dart';
import 'package:app_jspecas/modules/customer/domain/usecases/search_customer.dart';
import 'package:app_jspecas/modules/customer/domain/usecases/search_customers.dart';
import 'package:app_jspecas/modules/customer/presentation/bloc/customer_selector/customer_selector_states.dart';
import 'package:app_jspecas/modules/home/presentation/bloc/home_cubit.dart';
import 'package:app_jspecas/modules/princing_table/domain/usecases/delete_pricing_table.dart';
import 'package:app_jspecas/modules/princing_table/domain/usecases/get_pricing_table.dart';
import 'package:app_jspecas/modules/princing_table/domain/usecases/save_pricing_table.dart';
import 'package:app_jspecas/modules/shipping/domain/entities/shipping_option.dart';
import 'package:app_jspecas/modules/shipping/domain/usecases/shipping_option/delete_shipping_option.dart';
import 'package:app_jspecas/modules/shipping/domain/usecases/shipping_option/get_shipping_options.dart';
import 'package:app_jspecas/modules/shipping/domain/usecases/shipping_option/retrieve_shipping_option.dart';
import 'package:app_jspecas/modules/shipping/domain/usecases/shipping_option/save_shipping_option.dart';

class CustomerSelectorCubit extends Cubit<CustomerSelectorState> {
  late final SearchCustomer _searchCustomer;
  late final SearchCustomers _searchCustomers;
  late final RetrieveCustomer _retrieveCustomer;
  late final DeleteCustomer _deleteCustomer;
  late final SaveCustomer _saveCustomer;

  late final GetShippingOptions _getShippingOptions;
  late final SaveShippingOption _saveShippingOption;
  late final RetrieveShippingOption _retrieveShippingOption;
  late final DeleteShippingOption _deleteShippingOption;

  late final GetPricingTable _getPricingTable;
  late final SavePricingTable _savePricingTable;
  late final DeletePricingTable _deletePricingTable;

  late final GetUser _getUser;

  late final TextEditingController _customerDocumentController;
  late final GlobalKey<FormState> _formKey;

  Customer? _selectedCustomer;
  ShippingOption? _selectedShippingOption;
  final List<ShippingOption> _shippingOptions = [];
  final List<Customer> _customers = [];
  bool isShowingModal = false;
  Timer? _debounce;

  CustomerSelectorCubit({
    required SearchCustomer searchCustomer,
    required SearchCustomers searchCustomers,
    required RetrieveCustomer retrieveCustomer,
    required DeleteCustomer deleteCustomer,
    required SaveCustomer saveCustomer,
    required GetShippingOptions getShippingOptions,
    required SaveShippingOption saveShippingOption,
    required RetrieveShippingOption retrieveShippingOption,
    required DeleteShippingOption deleteShippingOption,
    required GetPricingTable getPricingTable,
    required SavePricingTable savePricingTable,
    required DeletePricingTable deletePricingTable,
    required GetUser getUser,
    required TextEditingController customerDocumentController,
    required GlobalKey<FormState> formKey,
  }) : super(CustomerSelectorInitial()) {
    _searchCustomer = searchCustomer;
    _searchCustomers = searchCustomers;
    _retrieveCustomer = retrieveCustomer;
    _deleteCustomer = deleteCustomer;
    _saveCustomer = saveCustomer;
    _getShippingOptions = getShippingOptions;
    _saveShippingOption = saveShippingOption;
    _retrieveShippingOption = retrieveShippingOption;
    _deleteShippingOption = deleteShippingOption;
    _getPricingTable = getPricingTable;
    _savePricingTable = savePricingTable;
    _deletePricingTable = deletePricingTable;
    _getUser = getUser;
    _customerDocumentController = customerDocumentController;
    _formKey = formKey;
  }

  TextEditingController get customerDocumentController =>
      _customerDocumentController;
  GlobalKey<FormState> get formKey => _formKey;

  Customer? get customer => _selectedCustomer;
  Customer? get cachedCustomer =>
      _retrieveCustomer(NoParams()).getOrElse(() => null);
  User? get user => _getUser(NoParams()).fold((_) => null, (user) => user);
  List<Customer> get customers => _customers;
  ShippingOption? get shippingOption => _selectedShippingOption;
  bool get validCustomer =>
      _selectedCustomer != null && _selectedShippingOption != null;
  List<ShippingOption> get shippingOptions => _shippingOptions;
  Timer? get debounce => _debounce;

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }

  void setIsShowingModal() {
    isShowingModal = !isShowingModal;
    log('isShowingModal: $isShowingModal');
  }

  bool get didChangeShippingOption {
    final oldShippingOption =
        _retrieveShippingOption(NoParams()).getOrElse(() => null);

    if (oldShippingOption == null) {
      return true;
    }

    log('oldShippingOption: ${oldShippingOption.value} - newShippingOption: ${_selectedShippingOption?.value}');

    return oldShippingOption.value != _selectedShippingOption?.value;
  }

  void setShippingOption({ShippingOption? shippingOption}) {
    if (shippingOption != null) {
      _selectedShippingOption = shippingOption;
      _customers.clear();
      _customerDocumentController.clear();
      return;
    }
    _selectedShippingOption =
        _retrieveShippingOption(NoParams()).getOrElse(() => null);
  }

  Future<void> propagateChanges() async {
    emit(CustomerSelectorLoading());
    // final orderWalletCubit = getIt<OrderWalletCubit>();
    final homeCubit = getIt<HomeCubit>();

    // await orderWalletCubit.initOrder();
    // await orderWalletCubit.updateProductPricing();
    await homeCubit.loadAllProducts();

    emit(CustomerSelectorLoaded(
      customer: _selectedCustomer,
      selectedShippingOption: _selectedShippingOption,
      shippingOptions: _shippingOptions,
    ));
  }

  Future<void> onSearchChanged(String searchTerm) async {
    emit(CustomerSelectorLoading());
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      if (searchTerm.isEmpty) {
        emit(CustomerSelectorLoaded(
          customers: _customers,
          customer: _selectedCustomer,
          shippingOptions: _shippingOptions,
        ));
        return;
      }

      await searchCustomers(searchTerm: searchTerm);
    });
  }

  Future<void> searchCustomers({required String searchTerm}) async {
    emit(CustomerSelectorLoading());
    final searchCustomersResult = await _searchCustomers(
      SearchCustomersParams(
        searchTerm: searchTerm,
      ),
    );

    searchCustomersResult.fold(
      (failure) {
        if (failure is CustomerNotFoundFailure) {
          _customers.clear();
          emit(
            CustomerSelectorLoaded(
              customers: _customers,
              customer: _selectedCustomer,
              shippingOptions: _shippingOptions,
            ),
          );
          return;
        }
        emit(CustomerSelectorError(
          title: Helpers.mapFailureToTitle(failure),
          message: Helpers.mapFailureToMessage(failure),
        ));
      },
      (customers) {
        _customers.clear();
        _customers.addAll(customers);
        emit(
          CustomerSelectorLoaded(
            customers: _customers,
            customer: _selectedCustomer,
            shippingOptions: _shippingOptions,
          ),
        );
      },
    );
  }

  Future<bool> selectCustomer({required Customer customer}) async {
    emit(CustomerSelectorLoading());

    // final getUser = getIt<GetUser>();
    // final user = getUser(NoParams());

    // final userSellerId = user.fold(
    //   (failure) => null,
    //   (user) => user.sellerId,
    // );

    // if (customer.sellerId != null &&
    //     customer.sellerId != "0" &&
    //     customer.sellerId != userSellerId) {
    //   emit(
    //     CustomerSelectorWarning(
    //       title: 'Aviso',
    //       message: 'Cliente não pertence a este vendedor',
    //     ),
    //   );

    //   emit(CustomerSelectorLoaded(
    //     customer: _selectedCustomer,
    //     shippingOptions: _shippingOptions,
    //   ));
    //   return false;
    // }

    final saveCustomerResult = await _saveCustomer(
      SaveCustomerParams(
        customer: customer,
      ),
    );

    return saveCustomerResult.fold(
      (failure) {
        emit(
          CustomerSelectorError(
            title: Helpers.mapFailureToTitle(failure),
            message: Helpers.mapFailureToMessage(failure),
          ),
        );
        return false;
      },
      (saveCustomer) async {
        _selectedCustomer = customer;
        // await _setPricingTable(pricingTableId: customer.pricingTableId);
        emit(CustomerSelectorLoaded(
          customer: customer,
          changeCustomer: true,
          shippingOptions: _shippingOptions,
        ));

        return true;
      },
    );
  }

  @Deprecated('Use searchCustomers instead')
  Future<bool> searchCustomer({required String customerDocument}) async {
    emit(CustomerSelectorLoading());

    final getUser = getIt<GetUser>();
    final user = getUser(NoParams());

    final userSellerId = user.fold(
      (failure) => null,
      (user) => user?.sellerId,
    );

    if (userSellerId == null) {
      emit(CustomerSelectorError(
        title: 'Erro',
        message: 'Não foi possível recuperar o seu usuário',
      ));
      customerDocumentController.clear();
      return false;
    }

    final searchCustomerResult = await _searchCustomer(
      SearchCustomerParams(
        customerDocument: customerDocument,
      ),
    );
    return await searchCustomerResult.fold(
      (failure) async {
        if (failure is InvalidCustomerForSellerIdFailure ||
            failure is CustomerNotFoundFailure) {
          emit(
            CustomerSelectorWarning(
              title: Helpers.mapFailureToTitle(failure),
              message: Helpers.mapFailureToMessage(failure),
            ),
          );
          return false;
        }

        emit(CustomerSelectorError(
          title: Helpers.mapFailureToTitle(failure),
          message: Helpers.mapFailureToMessage(failure),
        ));
        customerDocumentController.clear();
        return false;
      },
      (customer) async {
        _selectedCustomer = customer;
        // await _setPricingTable(pricingTableId: customer.pricingTableId);
        emit(CustomerSelectorLoaded(
          customer: customer,
          changeCustomer: true,
          shippingOptions: _shippingOptions,
        ));
        return true;
      },
    );
  }

  void retrieveCustomer() {
    emit(CustomerSelectorLoading());
    final retrieveCustomerResult = _retrieveCustomer(NoParams());

    retrieveCustomerResult.fold(
      (failure) {
        emit(CustomerSelectorError(
          title: Helpers.mapFailureToTitle(failure),
          message: Helpers.mapFailureToMessage(failure),
        ));
      },
      (customer) {
        _selectedCustomer = customer;
        emit(CustomerSelectorLoaded(
          customer: customer,
          shippingOptions: _shippingOptions,
        ));
      },
    );
  }

  void retrieveShippingOption() {
    emit(CustomerSelectorLoading());
    final retrieveShippingOptionResult = _retrieveShippingOption(NoParams());

    retrieveShippingOptionResult.fold(
      (failure) {
        emit(CustomerSelectorError(
          title: Helpers.mapFailureToTitle(failure),
          message: Helpers.mapFailureToMessage(failure),
        ));
      },
      (shippingOption) {
        _selectedShippingOption = shippingOption;
        emit(CustomerSelectorLoaded(
          selectedShippingOption: shippingOption,
          customer: _selectedCustomer,
          shippingOptions: _shippingOptions,
        ));
      },
    );
  }

  Future<void> loadShippingOptions() async {
    emit(CustomerSelectorLoading());
    final getShippingOptionsResult = await _getShippingOptions(NoParams());
    getShippingOptionsResult.fold(
      (failure) {
        emit(CustomerSelectorError(
          title: Helpers.mapFailureToTitle(failure),
          message: Helpers.mapFailureToMessage(failure),
        ));
      },
      (shippingOptions) {
        _shippingOptions.clear();
        _shippingOptions.addAll(shippingOptions);
        emit(CustomerSelectorLoaded(
          shippingOptions: _shippingOptions,
          customer: _selectedCustomer,
        ));
      },
    );
  }

  Future<void> saveShippingOption(
      {required ShippingOption shippingOption}) async {
    emit(CustomerSelectorLoading());

    final saveShippingOptionResult = await _saveShippingOption(
      SaveShippingOptionParams(
        shippingOption: shippingOption,
      ),
    );
    await saveShippingOptionResult.fold(
      (failure) {
        emit(CustomerSelectorError(
          title: Helpers.mapFailureToTitle(failure),
          message: Helpers.mapFailureToMessage(failure),
        ));
      },
      (_) async {
        _selectedShippingOption = shippingOption;
        emit(CustomerSelectorLoaded(
          selectedShippingOption: shippingOption,
          customer: _selectedCustomer,
          shippingOptions: _shippingOptions,
        ));
      },
    );
  }

  // ignore: unused_element
  Future<void> _setPricingTable({required int pricingTableId}) async {
    final getPricingTableResult = await _getPricingTable(
      GetPricingTableParams(
        id: pricingTableId,
      ),
    );

    await getPricingTableResult.fold((failure) {
      emit(CustomerSelectorError(
        title: Helpers.mapFailureToTitle(failure),
        message: Helpers.mapFailureToMessage(failure),
      ));
    }, (pricingTable) async {
      await _savePricingTable(
        SavePricingTableParams(pricingTable: pricingTable),
      );
    });
  }

  Future<void> clearData() async {
    emit(CustomerSelectorLoading());
    _selectedCustomer = null;
    _selectedShippingOption = null;
    _customerDocumentController.clear();
    _shippingOptions.clear();

    final deleteCustomerResult = await _deleteCustomer(NoParams());
    final deleteShippingOptionResult = await _deleteShippingOption(NoParams());
    final deletePricingTableResult = await _deletePricingTable(NoParams());

    if (deleteCustomerResult.isLeft() ||
        deleteShippingOptionResult.isLeft() ||
        deletePricingTableResult.isLeft()) {
      emit(CustomerSelectorError(
        title: 'Erro',
        message: 'Não foi possível limpar os dados',
      ));
      return;
    }
    emit(CustomerSelectorInitial());
  }
}
