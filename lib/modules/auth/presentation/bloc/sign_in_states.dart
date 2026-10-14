// Package imports:
import 'package:equatable/equatable.dart';

// Project imports:
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/auth/domain/access_mode_options.dart';
import 'package:app_jspecas/modules/auth/domain/entities/user.dart';
import 'package:app_jspecas/modules/user/domain/entities/user_preferences.dart';

abstract class SignInState extends Equatable {}

class SignInInitial extends SignInState {
  @override
  List<Object> get props => [];
}

class SignInCheckBoxChange extends SignInState {
  final UserType? userType;

  SignInCheckBoxChange({this.userType});

  @override
  List<Object?> get props => [userType];
}

class SignInLoading extends SignInState {
  final bool isResendingVerificationCode;
  final bool isVerifyingEmail;

  SignInLoading({
    this.isResendingVerificationCode = false,
    this.isVerifyingEmail = false,
  });

  @override
  List<Object> get props => [
        isResendingVerificationCode,
        isVerifyingEmail,
      ];
}

class SignInSuccess extends SignInState {
  @override
  List<Object> get props => [];
}

/// Credenciais OK — usuário escolhe o modo de acesso no drawer.
class SignInAwaitingAccessMode extends SignInState {
  final User user;
  final List<AccessModeOption> options;

  SignInAwaitingAccessMode({
    required this.user,
    required this.options,
  });

  @override
  List<Object?> get props => [user, options];
}

class SignInError extends SignInState implements BaseStateError {
  @override
  final String title;

  @override
  final String message;

  final bool signInError;

  SignInError({
    required this.title,
    required this.message,
    this.signInError = false,
  });

  @override
  List<Object> get props => [
        title,
        message,
        signInError,
      ];
}

class SignInWarning extends SignInState implements BaseStateError {
  @override
  final String title;

  @override
  final String message;

  final bool success;

  SignInWarning({
    required this.title,
    required this.message,
    this.success = false,
  });

  @override
  List<Object> get props => [title, message];
}

class SignInLoaded extends SignInState {
  final bool isPasswordVisible;

  SignInLoaded({
    required this.isPasswordVisible,
  });

  @override
  List<Object> get props => [
        isPasswordVisible,
      ];
}

class SignInVerification extends SignInState {
  final String message;

  SignInVerification({
    required this.message,
  });

  @override
  List<Object> get props => [
        message,
      ];
}

class SignInExistantWOPassword extends SignInState {
  final String message;

  SignInExistantWOPassword({
    required this.message,
  });

  @override
  List<Object> get props => [
        message,
      ];
}

class SignInResetPassword extends SignInState {
  final int userId;
  final String message;

  SignInResetPassword({
    required this.userId,
    required this.message,
  });

  @override
  List<Object> get props => [
        userId,
        message,
      ];
}
