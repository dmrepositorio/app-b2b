import 'package:equatable/equatable.dart';

abstract class SignUpState extends Equatable {}

class SignUpInitial extends SignUpState {
  @override
  List<Object> get props => [];
}

class SignUpLoading extends SignUpState {
  @override
  List<Object> get props => [];
}

class SignUpSuccess extends SignUpState {
  @override
  List<Object> get props => [];
}

class SignUpError extends SignUpState {
  final String title;
  final String message;

  SignUpError({
    required this.title,
    required this.message,
  });

  @override
  List<Object> get props => [title, message];
}
