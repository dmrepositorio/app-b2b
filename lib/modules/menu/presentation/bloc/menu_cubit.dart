// Dart imports:
import 'dart:async';
import 'dart:convert';

// Flutter imports:
import 'package:app_jspecas/core/firebase/data/models/user_filter_model.dart';
import 'package:app_jspecas/modules/favorite/presentation/bloc/favorite_cubit.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/presentation/bloc/negotiation_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/orders/orders_cubit.dart';
import 'package:flutter/foundation.dart';

// Package imports:
import 'package:bloc/bloc.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/firebase/domain/usecases/get_remote_config_stream.dart';
import 'package:app_jspecas/core/firebase/domain/usecases/remote_config.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/auth/domain/entities/user.dart';
import 'package:app_jspecas/modules/auth/domain/usecases/get_user.dart';
import 'package:app_jspecas/modules/auth/domain/usecases/sign_out.dart';
import 'package:app_jspecas/modules/company/presentation/bloc/company_selector_cubit.dart';
import 'package:app_jspecas/modules/customer/presentation/bloc/customer_selector/customer_selector_cubit.dart';
import 'package:app_jspecas/modules/home/presentation/bloc/home_cubit.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_state.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';

class MenuCubit extends Cubit<MenuState> {
  late final GetUser _getUser;
  late final SignOut _signOut;

  late final RemoteConfig _remoteConfig;
  late final GetRemoteConfigStream _getRemoteConfigStream;

  StreamSubscription<RemoteConfigUpdate>? _remoteConfigSubscription;

  User? _user;

  MenuCubit({
    required GetUser getUser,
    required SignOut signOut,
    required RemoteConfig remoteConfig,
    required GetRemoteConfigStream getRemoteConfigStream,
  }) : super(MenuInitial()) {
    _getUser = getUser;
    _signOut = signOut;
    _remoteConfig = remoteConfig;
    _getRemoteConfigStream = getRemoteConfigStream;

    checkFestaDoCaminhoneiroEvent();
  }

  User? get user => _getUser(NoParams()).fold((l) => null, (r) => r);
  StreamSubscription<RemoteConfigUpdate>? get remoteConfigSubscription =>
      _remoteConfigSubscription;
  bool get isFestaDoCaminhoneiroEvent =>
      firebaseRemoteConfig.getBool('IS_FESTA_DO_CAMINHONEIRO_EVENT');
  FirebaseRemoteConfig get firebaseRemoteConfig => _remoteConfig
      .call(NoParams())
      .getOrElse(() => FirebaseRemoteConfig.instance);

  Future<void> signOut() async {
    emit(MenuLoading());

    final orderWalletCubit = getIt<OrderWalletCubit>();
    final companySelectorCubit = getIt<CompanySelectorCubit>();
    final customerSelectorCubit = getIt<CustomerSelectorCubit>();
    final negotiationSelectorCubit = getIt<NegotiationCubit>();
    final homeCubit = getIt<HomeCubit>();
    final favoritesCubit = getIt<FavoriteCubit>();

    await companySelectorCubit.clearData();
    await orderWalletCubit.deleteOrder();
    await customerSelectorCubit.clearData();
    negotiationSelectorCubit.clearData();
    await homeCubit.clearData();
    await favoritesCubit.clearFavorites(userId: user!.id.toString());

    final result = await _signOut(NoParams());

    result.fold(
      (failure) {
        emit(MenuError(
          title: Helpers.mapFailureToTitle(failure),
          message: Helpers.mapFailureToMessage(failure),
        ));
      },
      (success) {
        if (!kIsWeb) {
          final router = getIt<GoRouter>();
          router.go(AppRoutes.signIn.path);
        }
        emit(MenuInitial());
      },
    );
  }

  Future<void> wipeData() async {
    emit(MenuLoading());

    final orderWalletCubit = getIt<OrderWalletCubit>();
    // final companySelectorCubit = getIt<CompanySelectorCubit>();
    final companySelectorCubit = getIt<CompanySelectorCubit>();
    final customerSelectorCubit = getIt<CustomerSelectorCubit>();
    final homeCubit = getIt<HomeCubit>();
    final ordersCubit = getIt<OrdersCubit>();
    // await companySelectorCubit.clearData();
    await orderWalletCubit.deleteOrder();
    ordersCubit.resetFilters();
    await customerSelectorCubit.clearData();
    await homeCubit.clearData();
    if (_user?.company != null) {
      await companySelectorCubit.selectCompany(company: _user!.company);
    }

    emit(MenuLoaded());
  }

  Future<void> checkFestaDoCaminhoneiroEvent() async {
    final remoteConfigStream = _getRemoteConfigStream(NoParams());

    remoteConfigStream.fold(
      (failure) {
        emit(MenuError(
          title: Helpers.mapFailureToTitle(failure),
          message: Helpers.mapFailureToMessage(failure),
        ));
      },
      (stream) {
        _remoteConfigSubscription = stream.listen(
          (event) {
            emit(MenuLoading());
            if (event.updatedKeys.contains('IS_FESTA_DO_CAMINHONEIRO_EVENT')) {
              firebaseRemoteConfig.fetchAndActivate().then((_) {
                firebaseRemoteConfig.getBool('IS_FESTA_DO_CAMINHONEIRO_EVENT');
                emit(MenuLoaded());
              });
            } else {
              firebaseRemoteConfig.getBool('IS_FESTA_DO_CAMINHONEIRO_EVENT');
              emit(MenuLoaded());
            }
          },
          onError: (error) {
            emit(MenuError(
              title: 'Error',
              message: 'Failed to fetch event status.',
            ));
          },
        );
      },
    );
  }

  bool isGoogleTestingAuth() {
    final usersResult =
        firebaseRemoteConfig.getString('USERS_TO_APPLY_SEARCH_FILTER');

    bool isFilterSearch = false;

    for (final user in jsonDecode(usersResult).toList()) {
      final userModel = UserFilterModel.fromJson(user);

      if (userModel.email == this.user?.email) {
        isFilterSearch = true;
        break;
      }
    }

    return isFilterSearch;
  }
}
