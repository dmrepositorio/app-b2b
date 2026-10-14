// Package imports:
import 'package:equatable/equatable.dart';

// Project imports:
import 'package:app_jspecas/core/errors/failures.dart';

abstract class MenuState extends Equatable {}

class MenuInitial extends MenuState {
  @override
  List<Object> get props => [];
}

class MenuLoading extends MenuState {
  @override
  List<Object> get props => [];
}

class MenuLoaded extends MenuState {
  @override
  List<Object> get props => [];
}

class MenuWarning extends MenuState {
  final String title;
  final String message;
  final bool isSignOut;

  MenuWarning({
    required this.title,
    required this.message,
    this.isSignOut = false,
  });

  @override
  List<Object> get props => [];
}

class MenuError extends MenuState implements BaseStateError {
  @override
  final String title;

  @override
  final String message;

  MenuError({
    required this.title,
    required this.message,
  });

  @override
  List<Object> get props => [];
}
