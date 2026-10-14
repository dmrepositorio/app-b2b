// Package imports:
import 'package:equatable/equatable.dart';

// Project imports:
import 'package:app_jspecas/core/errors/failures.dart';

abstract interface class CustomerCreatorState extends Equatable {}

class CustomerCreatorInitial extends CustomerCreatorState {
  @override
  List<Object> get props => [];
}

class CustomerCreatorLoading extends CustomerCreatorState {
  final bool showLoading;
  final bool isDetails;

  CustomerCreatorLoading({
    this.showLoading = true,
    this.isDetails = true,
  });

  @override
  List<Object> get props => [showLoading];
}

class CustomerCreatorSuccess extends CustomerCreatorState {
  final bool created;

  CustomerCreatorSuccess({
    this.created = false,
  });

  @override
  List<Object> get props => [created];
}

class CustomerCreatorError extends CustomerCreatorState
    implements BaseStateError {
  @override
  final String title;

  @override
  final String message;

  CustomerCreatorError(
      {required this.message, this.title = 'Erro ao criar cliente'});

  @override
  List<Object> get props => [message, title];
}

class CustomerCreatorWarning extends CustomerCreatorState {
  final String title;

  final String message;

  final bool shouldRedirect;

  final bool isSignUp;

  CustomerCreatorWarning({
    required this.message,
    this.title = 'Atenção',
    this.shouldRedirect = false,
    this.isSignUp = false,
  });

  @override
  List<Object> get props => [
        message,
        title,
        shouldRedirect,
        isSignUp,
      ];
}
