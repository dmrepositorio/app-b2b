import 'package:app_jspecas/core/errors/failures.dart';
import 'package:equatable/equatable.dart';

abstract class WebViewState extends Equatable {}

class WebViewInitial extends WebViewState {
  WebViewInitial();

  @override
  List<Object> get props => [];
}

class WebViewLoading extends WebViewState {
  final double progress;
  WebViewLoading({this.progress = 0});

  @override
  List<Object> get props => [progress];
}

class WebViewLoaded extends WebViewState {
  WebViewLoaded();

  @override
  List<Object> get props => [];
}

class WebViewError extends WebViewState implements BaseStateError {
  @override
  final String title;

  @override
  final String message;

  WebViewError({
    required this.title,
    required this.message,
  });

  @override
  List<Object> get props => [message];
}
