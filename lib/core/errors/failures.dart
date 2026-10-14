// Package imports:

import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final List properties;

  const Failure([
    this.properties = const <dynamic>[],
  ]);

  @override
  List<Object?> get props => [
        properties,
      ];
}

getFailureMessage(Failure failure) {
  switch (failure.runtimeType) {
    case ServerFailure:
      return (failure as ServerFailure).message;
    case CacheFailure:
      return (failure as CacheFailure).message;
    case UnexpectedFailure:
      return (failure as UnexpectedFailure).message;
    default:
      return 'Unexpected error';
  }
}

class ServerFailure extends Failure implements Equatable {
  final int statusCode;
  final String title;
  final String message;
  final String? traceId;
  final bool show;

  ServerFailure({
    required this.statusCode,
    required this.title,
    required this.message,
    this.traceId,
    this.show = true,
  }) : super(
          [
            statusCode,
            title,
            message,
            traceId,
            show,
          ],
        );
}

class CacheFailure extends Failure implements Equatable {
  final String title;
  final String message;

  CacheFailure({
    required this.title,
    required this.message,
  }) : super([
          title,
          message,
        ]);
}

class UnexpectedFailure extends Failure implements Equatable {
  final String title;
  final String? message;

  UnexpectedFailure({
    this.title = 'Erro desconhecido',
    required this.message,
  }) : super([
          title,
          message,
        ]);
}

class InvalidCustomerForSellerIdFailure extends Failure implements Equatable {
  final String title;
  final String message;
  InvalidCustomerForSellerIdFailure({
    this.title = 'Aviso',
    this.message = 'O cliente não pertence a este vendedor',
  }) : super([
          title,
          message,
        ]);
}

class CustomerNotFoundFailure extends Failure implements Equatable {
  final String title;
  final String message;
  CustomerNotFoundFailure({
    this.title = 'Aviso',
    this.message = 'Parceiro não encontrado',
  }) : super([
          title,
          message,
        ]);
}

class UserFoundWithoutPasswordFailure extends Failure implements Equatable {
  final String title;
  final String message;
  final int userId;
  UserFoundWithoutPasswordFailure({
    this.title = 'Aviso',
    this.message = 'Usuário cadastrado sem senha',
    required this.userId,
  }) : super([
          title,
          message,
          userId,
        ]);
}

class UserNotVerifiedFailure extends Failure implements Equatable {
  final String title;
  final String message;
  UserNotVerifiedFailure({
    this.title = 'Aviso',
    this.message = 'Usuário não verificado',
  }) : super([
          title,
          message,
        ]);
}

class FirebaseFailure extends Failure implements Equatable {
  final String title;
  final String message;
  FirebaseFailure({
    this.title = 'Erro no Firebase',
    required this.message,
  }) : super([
          title,
          message,
        ]);
}

abstract class BaseStateError {
  final String title;
  final String message;

  BaseStateError({
    required this.title,
    required this.message,
  });
}
