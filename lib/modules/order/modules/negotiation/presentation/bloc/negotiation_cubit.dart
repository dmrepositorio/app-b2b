import 'dart:convert';
import 'dart:developer';

import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/firebase/domain/usecases/remote_config.dart';
import 'package:app_jspecas/core/presentation/bloc/search_bar/search_bar_cubit.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/order/domain/entities/active_order.dart';
import 'package:app_jspecas/modules/order/domain/usecases/retrieve_active_order.dart';
import 'package:app_jspecas/modules/order/domain/usecases/save_active_order.dart';
import 'package:app_jspecas/modules/order/domain/usecases/update_order_negotiation_type.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/domain/entities/negotiation.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/domain/usecases/get_negotiations_by_operation_type.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/presentation/bloc/negotiation_state.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/presentation/widgets/negotiation_choice_card.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/product_details/product_details_cubit.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/search_result/search_result_cubit.dart';
import 'package:collection/collection.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NegotiationCubit extends Cubit<NegotiationState> {
  late final GetNegotiationsByOperationType _getNegotiationsByOperationType;

  late final RetrieveActiveOrder _retrieveActiveOrder;
  late final SaveActiveOrder _saveActiveOrder;

  late final RemoteConfig _remoteConfig;

  late final UpdateOrderNegotiationType _updateOrderNegotiationType;

  late final GlobalKey<PaginatedDataTableState> _negotiationTableKey;

  final List<Negotiation> _negotiations = [];
  final List<NegotiationChoice> _negotiationChoices = [];

  int selectedNegotiationChoiceIndex = 0;
  bool _showInstallments = false;

  NegotiationCubit({
    required GetNegotiationsByOperationType getNegotiationsByOperationType,
    required RetrieveActiveOrder retrieveActiveOrder,
    required SaveActiveOrder saveActiveOrder,
    required RemoteConfig remoteConfig,
    required UpdateOrderNegotiationType updateOrderNegotiationType,
    required GlobalKey<PaginatedDataTableState> negotiationTableKey,
  }) : super(NegotiationInitial()) {
    _getNegotiationsByOperationType = getNegotiationsByOperationType;
    _retrieveActiveOrder = retrieveActiveOrder;
    _saveActiveOrder = saveActiveOrder;
    _remoteConfig = remoteConfig;
    _updateOrderNegotiationType = updateOrderNegotiationType;
    _negotiationTableKey = negotiationTableKey;
  }

  ActiveOrder? get activeOrder =>
      _retrieveActiveOrder.call(NoParams()).getOrElse(() => null);

  List<Negotiation> get negotiations => _negotiations;
  List<NegotiationChoice> get negotiationChoices => _negotiationChoices;

  bool get isB2B => getIt<MenuCubit>().user?.profile?.isB2B ?? false;

  GlobalKey<PaginatedDataTableState> get negotiationTableKey =>
      _negotiationTableKey;

  FirebaseRemoteConfig get firebaseRemoteConfig => _remoteConfig
      .call(NoParams())
      .getOrElse(() => FirebaseRemoteConfig.instance);

  bool get showInstallments => _showInstallments;
  Negotiation get currentNegotiation {
    const defaultNegotiation = Negotiation(
      negotiationId: 128,
      description: 'Pix',
      subNegotiationId: 1,
      subNegotiationDescription: 'A Vista',
    );

    if (activeOrder != null) {
      final negotiation = activeOrder!.negotiation;
      if (negotiation != null) {
        return negotiation;
      }
    }
    return defaultNegotiation;
  }

  NegotiationChoice? get currentNegotiationChoice {
    if (_negotiationChoices.isEmpty ||
        selectedNegotiationChoiceIndex >= _negotiationChoices.length) {
      return null;
    }
    return _negotiationChoices[selectedNegotiationChoiceIndex];
  }

  Future<void> loadNegotiations() async {
    emit(NegotiationLoading(
      oldNegotiations: _negotiationChoices,
    ));

    late final num operationTypeId;

    if (activeOrder?.operationTypeId != null) {
      operationTypeId = activeOrder!.operationTypeId!;
    } else {
      operationTypeId = isB2B ? 1018 : 900;
    }

    final result = await _getNegotiationsByOperationType(
      GetNegotiationsByOperationTypeParams(
        operationTypeId: operationTypeId,
      ),
    );

    result.fold(
      (error) => emit(
        NegotiationError(
          message: Helpers.mapFailureToMessage(error),
        ),
      ),
      (negotiations) {
        if (negotiations.isEmpty) {
          emit(
            NegotiationEmpty(),
          );
          return;
        }
        _negotiations.clear();
        _negotiations.addAll(negotiations);

        if (isB2B) {
          final remoteB2BNegotiationChoices = jsonDecode(
            firebaseRemoteConfig.getString('B2B_CUSTOM_PAYMENT_OPTIONS'),
          );

          final negotiationChoices = remoteB2BNegotiationChoices
              .map<NegotiationChoice>(
                (negotiationChoice) => NegotiationChoice.fromJson(
                  negotiationChoice,
                ),
              )
              .toList();
          _negotiationChoices.clear();
          _negotiationChoices.addAll(negotiationChoices);
          for (final negotiationChoice in _negotiationChoices) {
            final negotiationsInstallments = negotiations
                .where(
                  (negotiation) => negotiationChoice.subNegotiationIds
                      .contains(negotiation.subNegotiationId),
                )
                .toList();

            //remove duplicated installments
            final uniqueNegotiationsInstallments =
                negotiationsInstallments.toSet().toList();

            negotiationChoice.installments = List<Negotiation>.from(
              uniqueNegotiationsInstallments,
            );
            negotiationChoice.allInstallments = List<Negotiation>.from(
              negotiationsInstallments,
            );
          }
        } else {
          List<NegotiationChoice> negotiationChoices = [];

          for (Negotiation negotiation in negotiations) {
            final subNegotiationId = negotiation.subNegotiationId;
            final subNegotiationDescription =
                negotiation.subNegotiationDescription;

            final negotiationChoiceIndex = negotiationChoices.indexWhere(
              (element) => element.subNegotiationIds.contains(subNegotiationId),
            );

            if (negotiationChoiceIndex == -1) {
              negotiationChoices.add(
                NegotiationChoice(
                  description: subNegotiationDescription,
                  subNegotiationIds: [subNegotiationId],
                  installments: [negotiation],
                ),
              );
            } else {
              negotiationChoices[negotiationChoiceIndex]
                  .installments
                  .add(negotiation);
              negotiationChoices[negotiationChoiceIndex].allInstallments =
                  List<Negotiation>.from(
                      negotiationChoices[negotiationChoiceIndex]
                          .allInstallments)
                    ..add(negotiation);
            }
          }

          _negotiationChoices.clear();
          _negotiationChoices.addAll(negotiationChoices);
        }

        selectedNegotiationChoiceIndex = _negotiationChoices.indexWhere(
          (element) => element.subNegotiationIds
              .contains(currentNegotiation.subNegotiationId),
        );

        if (currentNegotiationChoice != null &&
            currentNegotiationChoice!.installments.length == 1) {
          _showInstallments = false;
        } else {
          _showInstallments = true;
        }

        updateNegotiationIndicator();

        emit(
          NegotiationLoaded(
            negotiations: _negotiationChoices,
          ),
        );
      },
    );
  }

  Future<void> selectNegotiation(Negotiation negotiation) async {
    emit(NegotiationLoading(
      oldNegotiations: _negotiationChoices,
    ));
    final activeOrder = this.activeOrder;

    if (activeOrder == null) {
      emit(
        NegotiationError(
          message: 'Nenhum pedido ativo encontrado.',
        ),
      );
      return;
    }

    if (activeOrder.negotiation?.negotiationId != negotiation.negotiationId) {
      final result = await _updateOrderNegotiationType(
        UpdateOrderNegotiationTypeParams(
          negotiationTypeId: negotiation.negotiationId,
          orderId: activeOrder.id,
        ),
      );

      await result.fold(
        (error) {
          emit(
            NegotiationError(
              message: Helpers.mapFailureToMessage(error),
            ),
          );
          return;
        },
        (newOrder) async {
          await getIt<OrderWalletCubit>().loadOrder(
            loadOrderInfo: false,
            searchClearances: false,
            refresh: false,
            newOrder: newOrder,
          );
        },
      );

      if (result.isLeft()) {
        return;
      }
    }

    final updatedActiveOrder = ActiveOrder.now(
      id: activeOrder.id,
      customerId: activeOrder.customerId,
      corporativeName: activeOrder.corporativeName,
      negotiation: negotiation,
      operationTypeId: activeOrder.operationTypeId,
    );

    final saveActiveOrderResult = await _saveActiveOrder(
      SaveActiveOrderParams(
        activeOrder: updatedActiveOrder,
      ),
    );

    saveActiveOrderResult.fold(
      (error) => emit(
        NegotiationError(
          message: Helpers.mapFailureToMessage(error),
        ),
      ),
      (_) async {
        emit(
          NegotiationLoaded(
            negotiations: _negotiationChoices,
          ),
        );
        if (Helpers.getCurrentUrlPath(null).contains('/produtos/busca')) {
          final searchCubit = getIt<SearchResultCubit>();
          final barCubit = getIt<SearchBarCubit>();

          if (barCubit.controller.text.isNotEmpty) {
            searchCubit.searchProductsV2(
              type: barCubit.searchFilterType,
              query: barCubit.controller.text,
            );
          }
        }

        if (Helpers.getCurrentUrlPath(null).contains('/produtos/')) {
          final productDetailsCubit = getIt<ProductDetailsCubit>();

          await productDetailsCubit.loadProduct(
            productId: productDetailsCubit.product?.id ?? '',
          );
        }
      },
    );
  }

  Future<void> selectNegotiationChoice({
    required NegotiationChoice negotiationChoice,
  }) async {
    emit(NegotiationLoading(
      oldNegotiations: _negotiationChoices,
    ));
    selectedNegotiationChoiceIndex =
        negotiationChoices.indexOf(negotiationChoice);

    _negotiationTableKey.currentState?.pageTo(0);

    if (negotiationChoice.installments.length == 1) {
      _showInstallments = false;
      final negotiation = negotiationChoice.installments.first;

      selectNegotiation(negotiation);
    } else {
      _showInstallments = true;
      log('installments: ${negotiationChoice.installments.length}');
      emit(
        NegotiationLoaded(
          negotiations: _negotiationChoices,
        ),
      );
    }
  }

  void updateNegotiationIndicator({bool toggleState = false}) {
    if (toggleState) {
      emit(NegotiationLoading(
        oldNegotiations: _negotiationChoices,
      ));
    }
    final selectedNegotiationChoice = negotiationChoices.firstWhereOrNull(
        (element) => element.subNegotiationIds
            .contains(currentNegotiation.subNegotiationId));

    if (selectedNegotiationChoice != null) {
      final selectedNegotiationIndex = negotiationChoices
          .indexWhere((element) => element == selectedNegotiationChoice);
      if (selectedNegotiationIndex > 0) {
        final selectedNegotiation = negotiationChoices.removeAt(
          selectedNegotiationIndex,
        );
        negotiationChoices.insert(0, selectedNegotiation);
      }

      //move selectedInstallment to the first position
      final selectedInstallment = selectedNegotiationChoice.installments
          .firstWhereOrNull((element) =>
              element.negotiationId == currentNegotiation.negotiationId);
      if (selectedInstallment != null) {
        final selectedInstallmentIndex = selectedNegotiationChoice.installments
            .indexWhere((element) => element == selectedInstallment);
        if (selectedInstallmentIndex > 0) {
          final selectedInstallment = selectedNegotiationChoice.installments
              .removeAt(selectedInstallmentIndex);
          selectedNegotiationChoice.installments.insert(0, selectedInstallment);
        }
      }

      selectedNegotiationChoiceIndex = 0;
    }

    _negotiationTableKey.currentState?.pageTo(0);

    if (toggleState) {
      emit(
        NegotiationLoaded(
          negotiations: _negotiationChoices,
        ),
      );
    }
  }

  void searchNegotiationChoiceInstallments({String? search}) {
    emit(NegotiationLoading(
      oldNegotiations: _negotiationChoices,
    ));
    if (currentNegotiationChoice == null) return;

    // Use allInstallments as the source of truth
    final allInstallments = currentNegotiationChoice!.allInstallments;

    if (search != null && search.isNotEmpty && allInstallments.isNotEmpty) {
      final filteredInstallments = allInstallments
          .where((installment) => installment.description
              .toLowerCase()
              .contains(search.toLowerCase()))
          .toList();
      _negotiationChoices[selectedNegotiationChoiceIndex].installments =
          filteredInstallments;
    } else {
      _negotiationChoices[selectedNegotiationChoiceIndex].installments =
          List<Negotiation>.from(allInstallments);
    }
    emit(
      NegotiationLoaded(
        negotiations: _negotiationChoices,
      ),
    );
  }

  void clearData() {
    _negotiations.clear();
    _negotiationChoices.clear();
    selectedNegotiationChoiceIndex = 0;
    _showInstallments = false;
  }
}
