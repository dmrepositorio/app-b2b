// Flutter imports:
import 'package:app_jspecas/modules/auth/domain/usecases/create_external_user.dart';
import 'package:app_jspecas/modules/auth/domain/usecases/fetch_sign_in_components.dart';
import 'package:app_jspecas/modules/auth/domain/usecases/regenerate_verification_code.dart';
import 'package:app_jspecas/modules/auth/domain/usecases/request_password_reset.dart';
import 'package:app_jspecas/modules/auth/domain/usecases/reset_password.dart';
import 'package:app_jspecas/modules/auth/domain/usecases/user_exists.dart';
import 'package:app_jspecas/modules/auth/domain/usecases/verify_email.dart';
import 'package:app_jspecas/modules/auth/presentation/bloc/sign_up/sign_up_cubit.dart';
import 'package:flutter/material.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/auth/data/datasources/local_auth_datasource.dart';
import 'package:app_jspecas/modules/auth/data/datasources/remote_auth_datasource.dart';
import 'package:app_jspecas/modules/auth/data/repositories/auth_repository_impl.dart';
import 'package:app_jspecas/modules/auth/domain/repositories/auth_repository.dart';
import 'package:app_jspecas/modules/auth/domain/usecases/get_access_token.dart';
import 'package:app_jspecas/modules/auth/domain/usecases/get_user.dart';
import 'package:app_jspecas/modules/auth/domain/usecases/is_signed_in.dart';
import 'package:app_jspecas/modules/auth/domain/usecases/sign_in.dart';
import 'package:app_jspecas/modules/auth/domain/usecases/sign_out.dart';
import 'package:app_jspecas/modules/auth/presentation/bloc/sign_in_cubit.dart';

class AuthDependencyInjection implements DependencyInjection {
  @override
  Future<void> inject() async {
    // * Repositories
    getIt.registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(
        remoteAuthDatasource: getIt(),
        localAuthDatasource: getIt(),
      ),
    );

    // * Data Sources
    getIt.registerLazySingleton<RemoteAuthDatasource>(
      () => RemoteAuthDatasourceImpl(
        restClient: getIt(),
        environmentConfig: getIt(),
      ),
    );

    getIt.registerLazySingleton<LocalAuthDatasource>(
      () => LocalAuthDatasourceImpl(
        localClient: getIt(),
      ),
    );

    // * Use Cases
    getIt.registerLazySingleton<SignIn>(
      () => SignIn(
        repository: getIt(),
      ),
    );

    getIt.registerLazySingleton<SignOut>(
      () => SignOut(
        repository: getIt(),
      ),
    );

    getIt.registerLazySingleton<IsSignedIn>(
      () => IsSignedIn(
        repository: getIt(),
      ),
    );

    getIt.registerLazySingleton<GetUser>(
      () => GetUser(
        repository: getIt(),
      ),
    );

    getIt.registerLazySingleton<GetAccessToken>(
      () => GetAccessToken(
        repository: getIt(),
      ),
    );

    getIt.registerLazySingleton<UserExists>(
      () => UserExists(
        repository: getIt(),
      ),
    );

    getIt.registerLazySingleton<CreateExternalUser>(
      () => CreateExternalUser(
        repository: getIt(),
      ),
    );

    getIt.registerLazySingleton<RegenerateVerificationCode>(
      () => RegenerateVerificationCode(
        repository: getIt(),
      ),
    );

    getIt.registerLazySingleton<VerifyEmail>(
      () => VerifyEmail(
        repository: getIt(),
      ),
    );

    getIt.registerLazySingleton<RequestPasswordReset>(
      () => RequestPasswordReset(
        repository: getIt(),
      ),
    );

    getIt.registerLazySingleton<ResetPassword>(
      () => ResetPassword(
        repository: getIt(),
      ),
    );

    getIt.registerLazySingleton<FetchSignInComponents>(
      () => FetchSignInComponents(
        repository: getIt(),
      ),
    );

    // * Cubits
    getIt.registerFactory<TextEditingController>(
      () => TextEditingController(),
    );

    getIt.registerLazySingleton<SignInCubit>(
      () => SignInCubit(
        signIn: getIt(),
        setUserSentry: getIt(),
        isSignedIn: getIt(),
        getUser: getIt(),
        usernameController: getIt(),
        passwordController: getIt(),
        newPasswordController: getIt(),
        confirmPasswordController: getIt(),
        saveCompany: getIt(),
        retrieveCustomer: getIt(),
        createExternalUser: getIt(),
        regenerateVerificationCode: getIt(),
        verifyEmail: getIt(),
        requestPasswordReset: getIt(),
        resetPassword: getIt(),
        initiateExternalUserOrder: getIt(),
        saveActiveOrder: getIt(),
        getPricingTable: getIt(),
        savePricingTable: getIt(),
        retrieveUserPreferences: getIt(),
        updateUserPreferences: getIt(),
        formKey: GlobalKey<FormState>(),
        remoteConfig: getIt(),
        newPasswordFormKey: GlobalKey<FormState>(),
        fetchSignInComponents: getIt(),
      ),
    );

    getIt.registerLazySingleton<SignUpCubit>(
      () => SignUpCubit(
        retrieveCustomer: getIt(),
      ),
    );
  }
}
