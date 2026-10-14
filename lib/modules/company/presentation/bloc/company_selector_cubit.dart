// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/auth/domain/entities/user.dart';
import 'package:app_jspecas/modules/auth/domain/usecases/get_user.dart';
import 'package:app_jspecas/modules/company/domain/entities/company.dart';
import 'package:app_jspecas/modules/company/domain/usecases/delete_company.dart';
import 'package:app_jspecas/modules/company/domain/usecases/get_companies.dart';
import 'package:app_jspecas/modules/company/domain/usecases/retrieve_company.dart';
import 'package:app_jspecas/modules/company/domain/usecases/save_company.dart';
import 'package:app_jspecas/modules/company/presentation/bloc/company_selector_state.dart';
import 'package:app_jspecas/modules/order/domain/entities/active_order.dart';
import 'package:app_jspecas/modules/order/domain/usecases/retrieve_active_order.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:app_jspecas/modules/princing_table/domain/usecases/get_pricing_table.dart';
import 'package:app_jspecas/modules/princing_table/domain/usecases/save_pricing_table.dart';

class CompanySelectorCubit extends Cubit<CompanySelectorState> {
  late final GetCompanies _getCompanies;
  late final RetrieveCompany _retrieveCompany;
  late final SaveCompany _saveCompany;
  late final DeleteCompany _deleteCompany;
  late final GetPricingTable _getPricingTable;
  late final SavePricingTable _savePricingTable;
  late final GetUser _getUser;
  late final RetrieveActiveOrder _retrieveActiveOrder;
  late final TextEditingController _searchController;

  final List<Company> _companies = [];
  Company? _selectedCompany;

  CompanySelectorCubit({
    required GetCompanies getCompanies,
    required RetrieveCompany retrieveCompany,
    required SaveCompany saveCompany,
    required DeleteCompany deleteCompany,
    required GetPricingTable getPricingTable,
    required SavePricingTable savePricingTable,
    required GetUser getUser,
    required RetrieveActiveOrder retrieveActiveOrder,
    required TextEditingController searchController,
  }) : super(CompanySelectorInitial()) {
    _getCompanies = getCompanies;
    _retrieveCompany = retrieveCompany;
    _saveCompany = saveCompany;
    _deleteCompany = deleteCompany;
    _getPricingTable = getPricingTable;
    _savePricingTable = savePricingTable;
    _getUser = getUser;
    _retrieveActiveOrder = retrieveActiveOrder;
    _searchController = searchController;
  }

  User? get user => _getUser.call(NoParams()).fold((l) => null, (r) => r);
  List<Company> get companies => _companies;

  Company? get selectedCompany => _selectedCompany;
  ActiveOrder? get activeOrder =>
      _retrieveActiveOrder.call(NoParams()).fold((l) => null, (r) => r);
  TextEditingController get searchController => _searchController;

  Future<void> loadCompanies() async {
    emit(
      CompanySelectorLoading(
        lastSelectedCompany: _selectedCompany,
      ),
    );
    final result = await _getCompanies(NoParams());
    result.fold(
      (failure) {
        emit(
          CompanySelectorError(
            message: Helpers.mapFailureToMessage(failure),
          ),
        );
      },
      (companies) {
        _companies.clear();
        companies.sort((a, b) => a.id.compareTo(b.id));
        _companies.addAll(companies);

        final Company? cachedCompany =
            _retrieveCompany(NoParams()).getOrElse(() => null);

        if (cachedCompany != null) {
          companies.removeWhere((company) => company.id == cachedCompany.id);
          companies.insert(0, cachedCompany);
        }

        emit(CompanySelectorLoaded(
          companies: companies,
        ));
      },
    );
  }

  void onCompanySearchChanged(String value) {
    emit(CompanySelectorLoading(
      lastSelectedCompany: _selectedCompany,
    ));
    final filteredCompanies = _companies
        .where((company) =>
            company.fantasyName.toLowerCase().contains(value.toLowerCase()) ||
            company.id.toString().toLowerCase().contains(value.toLowerCase()))
        .toList();

    emit(CompanySelectorLoaded(
      companies: filteredCompanies,
    ));
  }

  void retrieveCompany() {
    final companyResult = _retrieveCompany(NoParams());

    companyResult.fold(
      (l) {
        emit(
          CompanySelectorError(
            message: Helpers.mapFailureToMessage(l),
          ),
        );
      },
      (company) {
        _selectedCompany = company;
        emit(CompanySelectorLoaded(
          companies: companies,
          selectedCompany: company,
        ));
      },
    );
  }

  Future<void> clearData() async {
    emit(CompanySelectorLoading(
      lastSelectedCompany: _selectedCompany,
    ));
    _selectedCompany = null;
    final deleteCompanyResult = await _deleteCompany(NoParams());

    deleteCompanyResult.fold(
      (l) {
        emit(
          CompanySelectorError(
            message: Helpers.mapFailureToMessage(l),
          ),
        );
      },
      (r) {
        emit(CompanySelectorInitial());
      },
    );
  }

  Future<void> selectCompany({
    required company,
    bool updateWallet = false,
  }) async {
    emit(CompanySelectorLoading(
      lastSelectedCompany: _selectedCompany,
    ));
    final saveCompanyResult =
        await _saveCompany(SaveCompanyParams(company: company));
    await saveCompanyResult.fold(
      (l) {
        emit(
          CompanySelectorError(
            message: Helpers.mapFailureToMessage(l),
          ),
        );
      },
      (r) async {
        _selectedCompany = company;
        _searchController.clear();

        if (await setPricingTable(pricingTableId: company.pricingTableId!)) {
          if (updateWallet && activeOrder != null) {
            await getIt<OrderWalletCubit>().updateStockCompany(
              stockCompany: company,
              loadOrderIfNecessary: true,
            );
          }

          // getIt<OrdersCubit>()
          //   ..resetPageAndOrders()
          //   ..loadOrders();

          emit(
            CompanySelectorLoaded(
              companies: companies,
              selectedCompany: company,
            ),
          );
          return;
        }

        emit(
          CompanySelectorError(
            message: 'Erro ao salvar empresa',
          ),
        );
      },
    );
  }

  Future<bool> setPricingTable({required pricingTableId}) async {
    final getPricingTableResult = await _getPricingTable(
      GetPricingTableParams(id: pricingTableId),
    );

    return getPricingTableResult.fold(
      (l) {
        emit(
          CompanySelectorError(
            message: Helpers.mapFailureToMessage(l),
          ),
        );
        return false;
      },
      (pricingTable) async {
        final savePricingTableResult = await _savePricingTable(
          SavePricingTableParams(pricingTable: pricingTable),
        );

        return await savePricingTableResult.fold(
          (l) {
            emit(
              CompanySelectorError(
                message: Helpers.mapFailureToMessage(l),
              ),
            );
            return false;
          },
          (r) {
            return true;
          },
        );
      },
    );
  }
}
