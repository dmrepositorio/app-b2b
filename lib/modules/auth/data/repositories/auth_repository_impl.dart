// Package imports:
import 'package:app_jspecas/modules/auth/data/models/token_model.dart';
import 'package:app_jspecas/modules/auth/data/models/user_model.dart';
import 'package:app_jspecas/modules/auth/domain/entities/auth_result.dart';
import 'package:app_jspecas/modules/auth/domain/entities/password_reset_result.dart';
import 'package:app_jspecas/modules/auth/domain/entities/user_exists_status.dart';
import 'package:contentful_api/core/model/mapping/mapping_entrys.dart';
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/auth/data/datasources/local_auth_datasource.dart';
import 'package:app_jspecas/modules/auth/data/datasources/remote_auth_datasource.dart';
import 'package:app_jspecas/modules/auth/domain/entities/user.dart';
import 'package:app_jspecas/modules/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final RemoteAuthDatasource remoteAuthDatasource;
  final LocalAuthDatasource localAuthDatasource;

  AuthRepositoryImpl({
    required this.remoteAuthDatasource,
    required this.localAuthDatasource,
  });

  @override
  Future<Either<Failure, AuthResult>> signIn({
    required String username,
    required String cgccpf,
    required String password,
    required String type,
  }) async {
    try {
      final localUser = localAuthDatasource.getUser();
      final localToken = localAuthDatasource.retrieveAccessToken();

      // O usuário em cache só vale acompanhado do token: quem já estava logado
      // antes da API passar a exigir `Authorization` tem usuário salvo e token
      // nenhum, e seguiria por aqui direto para um app que leva 401 em toda
      // tela. Sem token, faz o login de verdade e busca um.
      if (localUser != null &&
          localToken != null &&
          localToken.accessToken.isNotEmpty) {
        return Right(
          AuthResult(
            authorized: true,
            user: (null, localUser),
            token: localToken.accessToken,
          ),
        );
      }

      final authResult = await remoteAuthDatasource.signIn(
        username: username,
        cgccpf: cgccpf,
        password: password,
        type: type,
      );

      if (!authResult.authorized &&
          (authResult.user.$1 != null && authResult.user.$2 == null)) {
        return Left(
          UserFoundWithoutPasswordFailure(
            userId: authResult.user.$1!,
            message: authResult.message ?? 'Usuário encontrado sem senha',
          ),
        );
      }

      if (!authResult.authorized &&
          (authResult.user.$1 == null && authResult.user.$2 == null)) {
        return Left(
          UserNotVerifiedFailure(
            message: authResult.message ?? 'Usuário não verificado',
          ),
        );
      }

      if (authResult.authorized &&
          (authResult.user.$1 == null && authResult.user.$2 != null)) {
        // O token vai antes do usuário: é ele que o interceptor procura em
        // toda requisição. Salvar o usuário primeiro abriria a janela em que o
        // app se considera logado e ainda não tem com o que autenticar.
        if (authResult.token == null || authResult.token!.isEmpty) {
          return Left(
            ServerFailure(
              title: 'Sessão não iniciada',
              message:
                  'O servidor não devolveu o token de acesso. Atualize o '
                  'aplicativo ou fale com o suporte.',
              statusCode: 0,
            ),
          );
        }

        final tokenResult = await localAuthDatasource.saveAccessToken(
          token: TokenModel(accessToken: authResult.token!),
        );

        if (!tokenResult) {
          return Left(
            CacheFailure(
              title: 'Erro ao salvar sessão',
              message: 'Erro ao salvar o token de acesso localmente',
            ),
          );
        }

        final cacheResult = await localAuthDatasource.cacheUser(
          user: UserModel.fromEntity(
            user: authResult.user.$2!,
          ),
        );

        if (!cacheResult) {
          return Left(
            CacheFailure(
              title: 'Erro ao salvar usuário',
              message: 'Erro ao salvar usuário localmente',
            ),
          );
        }
      }

      return Right(authResult);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          title: e.title,
          message: e.message,
          statusCode: e.statusCode,
        ),
      );
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Either<Failure, String> getAccessToken() {
    try {
      final result = localAuthDatasource.retrieveAccessToken();

      if (result?.accessToken == null || result!.accessToken.isEmpty) {
        return Left(
          CacheFailure(
            title: 'Erro ao buscar token',
            message: 'Nenhum token salvo localmente',
          ),
        );
      }

      return Right(result.accessToken);
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Either<Failure, bool> isSignedIn() {
    try {
      final localUser = localAuthDatasource.getUser();
      final localToken = localAuthDatasource.retrieveAccessToken();

      // Mesma regra do signIn: usuário sem token não está logado para a API,
      // por mais que esteja salvo aqui. Quem atualizar o app com sessão antiga
      // cai na tela de login uma vez, e só.
      if (localUser == null ||
          localToken == null ||
          localToken.accessToken.isEmpty) {
        return const Right(false);
      }

      return const Right(true);
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    try {
      // Antes de apagar o token, que vai junto. Sem rede ou já vencida, sai
      // do mesmo jeito: a sessão cai sozinha no servidor.
      try {
        await remoteAuthDatasource.signOut();
      } catch (_) {}

      final deleteUserResult = await localAuthDatasource.deleteUser();
      final deleteTokenResult = await localAuthDatasource.deleteAccessToken();

      if (!deleteUserResult) {
        return Left(
          CacheFailure(
            title: 'Erro ao limpar usuário',
            message: 'Nenhum usuário salvo localmente',
          ),
        );
      }

      if (!deleteTokenResult) {
        return Left(
          CacheFailure(
            title: 'Erro ao limpar token',
            message: 'Nenhum token salvo localmente',
          ),
        );
      }

      return const Right(null);
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Either<Failure, User?> getUser() {
    try {
      final localUser = localAuthDatasource.getUser();

      return Right(localUser);
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, UserExistsStatus>> userExists(
      {required String cgccpf}) async {
    try {
      final result = await remoteAuthDatasource.userExists(cgccpf: cgccpf);

      return Right(result);
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, String>> createExternalUser({
    required String cgccpf,
    required String password,
  }) async {
    try {
      final result = await remoteAuthDatasource.createExternalUser(
        cgccpf: cgccpf,
        password: password,
      );

      return Right(result);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          title: e.title,
          message: e.message,
          statusCode: e.statusCode,
        ),
      );
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, String>> regenerateVerificationCode({
    required String cgccpf,
  }) async {
    try {
      final result = await remoteAuthDatasource.regenerateVerificationCode(
        cgccpf: cgccpf,
      );

      return Right(result);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          title: e.title,
          message: e.message,
          statusCode: e.statusCode,
        ),
      );
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, String>> verifyEmail({
    required String cgccpf,
    required String verificationCode,
  }) async {
    try {
      final result = await remoteAuthDatasource.verifyEmail(
        cgccpf: cgccpf,
        verificationCode: verificationCode,
      );

      return Right(result);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          title: e.title,
          message: e.message,
          statusCode: e.statusCode,
        ),
      );
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, PasswordResetResult>> requestPasswordReset({
    required String cgccpf,
  }) async {
    try {
      final result = await remoteAuthDatasource.requestPasswordReset(
        cgccpf: cgccpf,
      );

      return Right(result);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          title: e.title,
          message: e.message,
          statusCode: e.statusCode,
        ),
      );
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, String>> resetPassword({
    required String userId,
    required String password,
    required String verificationCode,
  }) async {
    try {
      final result = await remoteAuthDatasource.resetPassword(
        userId: userId,
        password: password,
        verificationCode: verificationCode,
      );

      return Right(result);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          title: e.title,
          message: e.message,
          statusCode: e.statusCode,
        ),
      );
    } on CacheException catch (e) {
      return Left(
        CacheFailure(
          title: e.title,
          message: e.message,
        ),
      );
    } on Exception catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, Components>> fetchSignInComponents() async {
    try {
      final response = await remoteAuthDatasource.fetchSignInComponents();

      return Right(response);
    } catch (e) {
      return Left(
        UnexpectedFailure(
          message: e.toString(),
        ),
      );
    }
  }
}
