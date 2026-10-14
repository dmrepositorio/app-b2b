// Package imports:
import 'package:app_jspecas/modules/auth/domain/entities/auth_result.dart';
import 'package:app_jspecas/modules/auth/domain/entities/password_reset_result.dart';
import 'package:app_jspecas/modules/auth/domain/entities/user_exists_status.dart';
import 'package:contentful_api/core/model/mapping/mapping_entrys.dart';
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/auth/domain/entities/user.dart';

abstract class AuthRepository {
  Future<Either<Failure, AuthResult>> signIn({
    required String username,
    required String cgccpf,
    required String password,
    required String type,
  });

  Future<Either<Failure, UserExistsStatus>> userExists({
    required String cgccpf,
  });

  Future<Either<Failure, String>> createExternalUser({
    required String cgccpf,
    required String password,
  });

  Future<Either<Failure, String>> regenerateVerificationCode({
    required String cgccpf,
  });

  Future<Either<Failure, String>> verifyEmail({
    required String cgccpf,
    required String verificationCode,
  });

  Future<Either<Failure, PasswordResetResult>> requestPasswordReset({
    required String cgccpf,
  });

  Future<Either<Failure, String>> resetPassword({
    required String userId,
    required String password,
    required String verificationCode,
  });

  Future<Either<Failure, void>> signOut();

  Either<Failure, bool> isSignedIn();

  Either<Failure, String> getAccessToken();

  Either<Failure, User?> getUser();

  Future<Either<Failure, Components>> fetchSignInComponents();
}
