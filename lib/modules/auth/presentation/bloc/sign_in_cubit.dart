// Flutter imports:
import 'package:app_jspecas/core/firebase/domain/usecases/remote_config.dart';
import 'package:app_jspecas/core/sentry_log/domain/usecases/set_user_sentry.dart';
import 'package:app_jspecas/modules/auth/data/models/user_model.dart';
import 'package:app_jspecas/modules/auth/domain/usecases/get_user.dart';
import 'package:app_jspecas/modules/company/domain/entities/company.dart';
import 'package:app_jspecas/modules/company/presentation/bloc/company_selector_cubit.dart';
import 'package:contentful_api/modules/sign_in_page/data/models/sign_in_content_model.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'dart:developer';
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/auth/domain/usecases/create_external_user.dart';
import 'package:app_jspecas/modules/auth/domain/usecases/fetch_sign_in_components.dart';
import 'package:app_jspecas/modules/auth/domain/usecases/regenerate_verification_code.dart';
import 'package:app_jspecas/modules/auth/domain/usecases/request_password_reset.dart';
import 'package:app_jspecas/modules/auth/domain/usecases/reset_password.dart';
import 'package:app_jspecas/modules/auth/domain/usecases/verify_email.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer.dart';
import 'package:app_jspecas/modules/customer/domain/usecases/retrieve_customer.dart';
import 'package:app_jspecas/modules/order/domain/entities/active_order.dart';
import 'package:app_jspecas/modules/order/domain/usecases/initiate_external_user_order.dart';
import 'package:app_jspecas/modules/order/domain/usecases/save_active_order.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/orders/orders_cubit.dart';
import 'package:app_jspecas/modules/user/data/models/user_preferences_model.dart';
import 'package:app_jspecas/modules/user/domain/entities/user_preferences.dart';
import 'package:app_jspecas/modules/user/domain/usecases/retrieve_user_preferences.dart';
import 'package:app_jspecas/modules/user/domain/usecases/update_user_preferences.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:contentful_api/core/helper/contentful_helper.dart';
import 'package:contentful_api/core/model/mapping/mapping_entrys.dart';

import 'package:flutter/material.dart';

// Package imports:
import 'package:bloc/bloc.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/auth/domain/access_mode_options.dart';
import 'package:app_jspecas/modules/auth/domain/entities/user.dart';
import 'package:app_jspecas/modules/auth/domain/usecases/is_signed_in.dart';
import 'package:app_jspecas/modules/auth/domain/usecases/sign_in.dart';
import 'package:app_jspecas/modules/auth/presentation/bloc/sign_in_states.dart';
import 'package:app_jspecas/modules/company/domain/usecases/save_company.dart';
import 'package:app_jspecas/modules/princing_table/domain/usecases/get_pricing_table.dart';
import 'package:app_jspecas/modules/princing_table/domain/usecases/save_pricing_table.dart';

enum PasswordField { newPassword, confirmPassword }

class SignInCubit extends Cubit<SignInState> {
  late final TextEditingController _usernameController;
  late final TextEditingController _passwordController;

  late final SignIn _signIn;
  late final SetUserSentry _setUserSentry;
  late final IsSignedIn _isSignedIn;
  late final GetUser _getUser;

  late final GetPricingTable _getPricingTable;
  late final SavePricingTable _savePricingTable;
  late final RetrieveUserPreferences _retrieveUserPreferences;
  late final UpdateUserPreferences _updateUserPreferences;

  late final SaveCompany _saveCompany;

  late final RetrieveCustomer _retrieveCustomer;
  late final CreateExternalUser _createExternalUser;
  late final RegenerateVerificationCode _regenerateVerificationCode;
  late final VerifyEmail _verifyEmail;
  late final RequestPasswordReset _requestPasswordReset;
  late final ResetPassword _resetPassword;

  late final InitiateExternalUserOrder _initiateExternalUserOrder;
  late final SaveActiveOrder _saveActiveOrder;

  late final GlobalKey<FormState> _formKey;

  late final RemoteConfig _remoteConfig;
  late final TextEditingController _newPasswordController;
  late final TextEditingController _confirmPasswordController;

  late final GlobalKey<FormState> _newPasswordFormKey;

  late final FetchSignInComponents _fetchSignInComponents;

  SignInCubit({
    required TextEditingController usernameController,
    required TextEditingController passwordController,
    required SignIn signIn,
    required SetUserSentry setUserSentry,
    required IsSignedIn isSignedIn,
    required GetUser getUser,
    required GetPricingTable getPricingTable,
    required SavePricingTable savePricingTable,
    required SaveCompany saveCompany,
    required RetrieveCustomer retrieveCustomer,
    required CreateExternalUser createExternalUser,
    required RegenerateVerificationCode regenerateVerificationCode,
    required VerifyEmail verifyEmail,
    required RequestPasswordReset requestPasswordReset,
    required ResetPassword resetPassword,
    required InitiateExternalUserOrder initiateExternalUserOrder,
    required SaveActiveOrder saveActiveOrder,
    required RetrieveUserPreferences retrieveUserPreferences,
    required UpdateUserPreferences updateUserPreferences,
    required GlobalKey<FormState> formKey,
    required RemoteConfig remoteConfig,
    required TextEditingController newPasswordController,
    required TextEditingController confirmPasswordController,
    required GlobalKey<FormState> newPasswordFormKey,
    required FetchSignInComponents fetchSignInComponents,
  }) : super(SignInInitial()) {
    _usernameController = usernameController;
    _passwordController = passwordController;
    _signIn = signIn;
    _setUserSentry = setUserSentry;
    _isSignedIn = isSignedIn;
    _getUser = getUser;
    _getPricingTable = getPricingTable;
    _savePricingTable = savePricingTable;
    _retrieveUserPreferences = retrieveUserPreferences;
    _updateUserPreferences = updateUserPreferences;
    _retrieveCustomer = retrieveCustomer;
    _initiateExternalUserOrder = initiateExternalUserOrder;
    _saveActiveOrder = saveActiveOrder;
    _saveCompany = saveCompany;
    _createExternalUser = createExternalUser;
    _regenerateVerificationCode = regenerateVerificationCode;
    _resetPassword = resetPassword;
    _verifyEmail = verifyEmail;
    _requestPasswordReset = requestPasswordReset;
    _formKey = formKey;
    _remoteConfig = remoteConfig;
    _newPasswordController = newPasswordController;
    _confirmPasswordController = confirmPasswordController;
    _newPasswordFormKey = newPasswordFormKey;
    _fetchSignInComponents = fetchSignInComponents;

    _fetchCustomImageSignIn();
  }

  String _username = '';
  String _password = '';
  bool hasError = false;
  Company? _company;

  EntryFields? _entryFields;
  Map<String, Asset> _assets = {};
  SignInContentModel? _contentSignInModel;

  String _verificationCode = '';
  String _newPassword = '';
  String _confirmPassword = '';

  bool isShowingSnackBar = false;

  String get username => _username;
  String get password => _password;
  /// Preferência em memória (evita race com persistência no toggle do checkbox).
  UserType? _sessionUserType;
  AppAccessMode? _accessMode;

  AppAccessMode? get accessMode => _accessMode;

  UserPreferences get userPreferences {
    final stored = _retrieveUserPreferences(NoParams())
        .getOrElse(() => UserPreferences.newUserPreferences());
    if (_sessionUserType == null) return stored;
    return UserPreferences(
      userType: _sessionUserType!,
      isCreatingAccount: stored.isCreatingAccount,
      isDarkMode: stored.isDarkMode,
    );
  }

  bool get isSeller => userPreferences.userType == UserType.seller;

  Customer? get customer => _retrieveCustomer(NoParams()).getOrElse(() => null);

  TextEditingController get usernameController => _usernameController;
  TextEditingController get passwordController => _passwordController;
  GlobalKey<FormState> get formKey => _formKey;

  FirebaseRemoteConfig get firebaseRemoteConfig => _remoteConfig
      .call(NoParams())
      .getOrElse(() => FirebaseRemoteConfig.instance);
  TextEditingController get newPasswordController => _newPasswordController;
  TextEditingController get confirmPasswordController =>
      _confirmPasswordController;
  String get verificationCode => _verificationCode;
  String get newPassword => _newPassword;
  String get confirmPassword => _confirmPassword;

  GlobalKey<FormState> get newPasswordFormKey => _newPasswordFormKey;

  bool get isPasswordVisible =>
      state is SignInLoaded && (state as SignInLoaded).isPasswordVisible;

  bool get hasValueInNewPasswordForm =>
      _verificationCode.isNotEmpty ||
      _newPasswordController.text.isNotEmpty ||
      _confirmPasswordController.text.isNotEmpty;

  @override
  Future<void> close() {
    _usernameController.dispose();
    _passwordController.dispose();
    return super.close();
  }

  bool isAuthenticated() {
    final result = _isSignedIn(NoParams());
    return result.fold((failure) => false, (isSignedIn) {
      final user = _getUser(NoParams()).fold((l) => null, (r) => r);
      if (user == null) {
        return false;
      }

      if (!isSignedIn) {
        return false;
      }
      if (user.sellerId != null) {
        final userSentry = UserModel.fromEntity(
          user: user,
        ).copyWith(
          password: _password,
        );
        _setUserSentry(SetUserSentryParam(user: userSentry));
      }
      return user.sellerId != null;
    });
  }

  void clearNewPasswordForm() {
    _verificationCode = '';
    _newPassword = '';
    _confirmPassword = '';
    _newPasswordController.clear();
    _confirmPasswordController.clear();
  }

  void setUsername(String username) {
    _username = username;
  }

  void setPassword(String password) {
    _password = password;
  }

  /// Credenciais de homolog documentadas em @guide (vendor Gilliard + CCP).
  static const _devSellerUsername = 'GILLIARD.DEV';
  static const _devB2bCnpj = '36.668.501/0001-98';
  static const _devPassword = 'social123';

  void fillDevLogin() {
    if (!Helpers.showDevLoginShortcut) return;

    final username = isSeller ? _devSellerUsername : _devB2bCnpj;
    _username = username;
    _password = _devPassword;
    _usernameController.text = username;
    _passwordController.text = _devPassword;
    emit(SignInLoaded(isPasswordVisible: isPasswordVisible));
  }

  void setIsShowingSnackBar(bool isShowingSnackBar) {
    this.isShowingSnackBar = isShowingSnackBar;
  }

  void setVerificationCode(String verificationCode) {
    emit(SignInLoading());
    _verificationCode = verificationCode;
    emit(SignInLoaded(isPasswordVisible: isPasswordVisible));
  }

  void setNewPassword(String newPassword) {
    emit(SignInLoading());
    _newPassword = newPassword;
    emit(SignInLoaded(isPasswordVisible: isPasswordVisible));
  }

  void setConfirmPassword(String confirmPassword) {
    emit(SignInLoading());
    _confirmPassword = confirmPassword;
    emit(SignInLoaded(isPasswordVisible: isPasswordVisible));
  }

  Future<void> setIsCreatingAccount(bool isCreatingAccount) async {
    emit(SignInLoading());
    final result = await _updateUserPreferences(
      UpdateUserPreferencesParams(
        userPreferences:
            UserPreferencesModel.fromEntity(userPreferences: userPreferences)
                .copyWith(
          isCreatingAccount: isCreatingAccount,
        ),
      ),
    );

    result.fold(
      (failure) {
        emit(
          SignInError(
            title: Helpers.mapFailureToTitle(failure),
            message: Helpers.mapFailureToMessage(failure),
          ),
        );
      },
      (success) {
        emit(
          SignInLoaded(
            isPasswordVisible: isPasswordVisible,
          ),
        );
      },
    );
  }

  Future<void> saveUserType({required UserType userType}) async {
    // Atualiza na hora (validação Usuário vs CNPJ); ValueKey no campo limpa erro stale.
    _sessionUserType = userType;
    emit(SignInCheckBoxChange(userType: userType));

    final result = await _updateUserPreferences(
      UpdateUserPreferencesParams(
        userPreferences:
            UserPreferencesModel.fromEntity(userPreferences: userPreferences)
                .copyWith(
          userType: userType,
        ),
      ),
    );

    result.fold(
      (failure) {
        _sessionUserType = null;
        emit(
          SignInError(
            title: Helpers.mapFailureToTitle(failure),
            message: Helpers.mapFailureToMessage(failure),
          ),
        );
      },
      (_) {},
    );
  }

  Future<void> signIn() async {
    emit(SignInLoading());

    final result = await _signIn(
      SignInParams(
        username: _username,
        cgccpf: Helpers.sanitizeDocument(_username),
        password: _password,
        type: userPreferences.userType.value,
      ),
    );

    result.fold(
      (failure) {
        if (failure is UserFoundWithoutPasswordFailure) {
          emit(
            SignInExistantWOPassword(
              message: failure.message,
            ),
          );
          return;
        }

        if (failure is UserNotVerifiedFailure) {
          emit(
            SignInVerification(
              message: failure.message,
            ),
          );
          return;
        }

        emit(
          SignInError(
            title: Helpers.mapFailureToTitle(failure),
            message: Helpers.mapFailureToMessage(failure),
            signInError: true,
          ),
        );
      },
      (user) async {
        if (user.user.$2 == null) {
          emit(
            SignInError(
              title: 'Erro',
              message: 'Login autorizado, mas a API não devolveu o usuário.',
            ),
          );
          return;
        }

        final loggedUser = user.user.$2!;
        final options = accessOptionsForRole(loggedUser.profile?.description);

        if (options.length == 1) {
          await confirmAccessMode(options.first.mode, user: loggedUser);
          return;
        }

        emit(
          SignInAwaitingAccessMode(
            user: loggedUser,
            options: options,
          ),
        );
      },
    );
  }

  Future<void> createExternalUser({
    VoidCallback? onInvalidCustomer,
    VoidCallback? onCreated,
  }) async {
    emit(SignInLoading());

    if (customer == null || customer?.personType != 'J') {
      emit(
        SignInError(
          title: 'Erro',
          message: 'Cadastro inválido',
        ),
      );
      onInvalidCustomer?.call();
      return;
    }

    final result = await _createExternalUser(
      CreateExternalUserParams(
        cgccpf: Helpers.sanitizeDocument(customer!.document!),
        password: _newPasswordController.text,
      ),
    );

    result.fold(
      (failure) {
        emit(
          SignInError(
            title: Helpers.mapFailureToTitle(failure),
            message: Helpers.mapFailureToMessage(failure),
          ),
        );
      },
      (success) async {
        emit(SignInVerification(
          message: success,
        ));
        _clear();
      },
    );
  }

  void cancelAccessModeSelection() {
    emit(SignInLoaded(isPasswordVisible: isPasswordVisible));
  }

  Future<void> confirmAccessMode(
    AppAccessMode mode, {
    User? user,
  }) async {
    final resolvedUser = user ?? _getUser(NoParams()).fold((_) => null, (r) => r);
    if (resolvedUser == null) {
      emit(
        SignInError(
          title: 'Erro',
          message: 'Sessão expirada. Entre novamente.',
        ),
      );
      return;
    }

    emit(SignInLoading());
    _accessMode = mode;

    await loadCompany(user: resolvedUser);

    final userSentry = UserModel.fromEntity(
      user: resolvedUser,
    ).copyWith(
      password: _password,
    );
    _setUserSentry(SetUserSentryParam(user: userSentry));

    _clear();
  }

  Future<void> loadCompany({required User user}) async {
    if (user.company?.id == null) {
      emit(
        SignInError(
          title: 'Erro',
          message: 'Usuário não possui empresa',
        ),
      );
      return;
    }
    final result = await _getPricingTable(
      GetPricingTableParams(
        id: user.company!.pricingTableId.toInt(),
      ),
    );

    final saveFinancialCompanyResult = await _saveCompany(
      SaveCompanyParams(
        company: user.company!,
      ),
    );

    saveFinancialCompanyResult.fold((failure) {
      emit(
        SignInError(
          title: Helpers.mapFailureToTitle(failure),
          message: Helpers.mapFailureToMessage(failure),
        ),
      );
    }, (financialCompany) {});

    await result.fold((failure) {
      emit(
        SignInError(
          title: Helpers.mapFailureToTitle(failure),
          message: Helpers.mapFailureToMessage(failure),
        ),
      );
    }, (pricingTable) async {
      await _savePricingTable(
        SavePricingTableParams(
          pricingTable: pricingTable,
        ),
      );
      if (userPreferences.userType == UserType.b2b) {
        if (user.sellerId == null ||
            user.company == null ||
            user.resultCenter == null) {
          emit(
            SignInError(
              title: 'Erro',
              message:
                  'Usuário não possui dados de vendedor ou centro de resultado',
            ),
          );
          return;
        }

        if (user.customer == null) {
          emit(
            SignInError(
              title: 'Erro',
              message: 'Usuário não possui cadastro',
            ),
          );
          return;
        }

        final result = await _initiateExternalUserOrder(
          InitiateExternalUserOrderParams(
            sellerId: user.sellerId!,
            companyId: user.company!.id,
            negotiationCompanyId: user.company!.id,
            operationTypeId: (user.profile?.isB2B ?? false) ? 1020 : 900,
            customerId: user.customer!.id,
            pricingTableId: pricingTable.id,
            resultCenterId: user.resultCenter!.id!,
          ),
        );

        await result.fold(
          (failure) {
            emit(
              SignInError(
                title: Helpers.mapFailureToTitle(failure),
                message: Helpers.mapFailureToMessage(failure),
              ),
            );
          },
          (orderResult) async {
            await _saveActiveOrder(
              SaveActiveOrderParams(
                activeOrder: ActiveOrder.now(
                  id: orderResult.id,
                  customerId: user.customer!.id,
                  negotiation: orderResult.negotiation,
                  operationTypeId: orderResult.operationTypeId,
                ),
              ),
            );
            _company = orderResult.company;
          },
        );
      }

      if (_company != null) {
        getIt<CompanySelectorCubit>().selectCompany(company: _company!);
      } else if (user.company != null) {
        getIt<CompanySelectorCubit>().selectCompany(company: user.company!);
      }
      getIt<OrdersCubit>()
        ..resetPageAndOrders()
        ..loadOrders();
      emit(SignInSuccess());
    });
  }

  void showPassword() async {
    if (state is SignInLoaded && (state as SignInLoaded).isPasswordVisible) {
      emit(SignInLoaded(
        isPasswordVisible: false,
      ));
    } else {
      emit(SignInLoaded(
        isPasswordVisible: true,
      ));
    }
  }

  void _clear() {
    _usernameController.clear();
    _passwordController.clear();
  }

  bool showCreateAccount() {
    final showCreateAccount =
        firebaseRemoteConfig.getBool('INACTIVE_CREATE_ACCOUNT');
    return !showCreateAccount;
  }

  Future<void> resendVerificationCode() async {
    emit(SignInLoading(
      isResendingVerificationCode: true,
    ));

    final result = await _regenerateVerificationCode(
      RegenerateVerificationCodeParams(
        cgccpf: Helpers.sanitizeDocument(
          customer?.document ?? _usernameController.text,
        ),
      ),
    );

    result.fold(
      (failure) {
        emit(
          SignInError(
            title: Helpers.mapFailureToTitle(failure),
            message: Helpers.mapFailureToMessage(failure),
          ),
        );
      },
      (success) {
        emit(SignInWarning(
          title: 'Aviso',
          message: success,
        ));
      },
    );
  }

  Future<void> verifyEmail({VoidCallback? onVerified}) async {
    emit(SignInLoading(
      isVerifyingEmail: true,
    ));

    final result = await _verifyEmail(
      VerifyEmailParams(
        cgccpf: Helpers.sanitizeDocument(
            customer?.document ?? _usernameController.text),
        verificationCode: _verificationCode,
      ),
    );

    result.fold(
      (failure) {
        emit(
          SignInError(
            title: Helpers.mapFailureToTitle(failure),
            message: Helpers.mapFailureToMessage(failure),
          ),
        );
      },
      (success) async {
        emit(
          SignInWarning(
            title: 'Aviso',
            message: success,
            success: true,
          ),
        );
        await setIsCreatingAccount(false);
        onVerified?.call();
        _clear();
      },
    );
  }

  Future<void> requestPasswordReset() async {
    emit(SignInLoading());

    String? document;

    if (_usernameController.text.isNotEmpty) {
      document = _usernameController.text;
    } else {
      document = _username;
    }

    if (document.isEmpty) {
      emit(
        SignInError(
          title: 'Erro',
          message: 'Informe seu CNPJ para recuperar a senha',
        ),
      );
      return;
    }

    final result = await _requestPasswordReset(
      RequestPasswordResetParams(
        cgccpf: Helpers.sanitizeDocument(document),
      ),
    );

    result.fold(
      (failure) {
        emit(
          SignInError(
            title: Helpers.mapFailureToTitle(failure),
            message: Helpers.mapFailureToMessage(failure),
          ),
        );
      },
      (success) {
        emit(
          SignInResetPassword(
            userId: success.userId.toInt(),
            message: success.message,
          ),
        );
      },
    );
  }

  Future<void> resetPassword(
      {VoidCallback? onReset, required int userId}) async {
    emit(SignInLoading());

    if (_newPasswordController.text.isEmpty) {
      emit(
        SignInError(
          title: 'Erro',
          message: 'Senha inválida',
        ),
      );
      return;
    }

    final result = await _resetPassword(
      ResetPasswordParams(
        userId: userId.toString(),
        password: _newPasswordController.text,
        verificationCode: _verificationCode,
      ),
    );

    result.fold(
      (failure) {
        emit(
          SignInError(
            title: Helpers.mapFailureToTitle(failure),
            message: Helpers.mapFailureToMessage(failure),
          ),
        );
      },
      (success) {
        emit(
          SignInWarning(
            title: 'Aviso',
            message: success,
            success: true,
          ),
        );
        onReset?.call();
        _clear();
      },
    );
  }

  void clear() {
    _clear();
    emit(SignInInitial());
  }

  Future<void> _fetchCustomImageSignIn() async {
    // Fundo é asset local — sem loading na abertura (só splash nativo).
    // Contentful fica em background silencioso, se ainda existir.
    try {
      final componentSignIn = await _fetchSignInComponents(NoParams());

      componentSignIn.fold(
        (failure) {
          log('Error on loading custom image signIn (contentful)');
        },
        (success) {
          _entryFields = success.items.firstOrNull?.fields.entry;
          _assets = ContentFulHelper.getMappedAssets(success.includes.asset);

          _handleImageBackgroundSignInPage();
        },
      );
      log('$_assets');
    } catch (e) {
      log('Error in _fetchCustomImageSignIn - Stack: $e');
    }
  }

  void _handleImageBackgroundSignInPage() {
    if (_entryFields != null) {
      final assetWeb = _assets[_entryFields?.imageSignInWeb?.sys.id];
      final assetMobile = _assets[_entryFields?.imageSignInMobile?.sys.id];

      final signInContent =
          SignInContentModel.fromEntry(_entryFields!, assetWeb, assetMobile);

      if (signInContent.isActive) {
        _contentSignInModel = signInContent;
      }
    }
  }

  ImageProvider<Object> getImageBackground() {
    // Fundo local Social Distribuidora (sem CMS legado).
    return const AssetImage('assets/images/background.jpg');
  }
}
