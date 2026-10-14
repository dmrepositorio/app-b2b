// Package imports:
import 'package:equatable/equatable.dart';

// Project imports:
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/product/domain/entities/product.dart';

abstract class HomeState extends Equatable {}

class HomeInitial extends HomeState {
  @override
  List<Object> get props => [];
}

class HomeLoading extends HomeState {
  HomeLoading();

  @override
  List<Object> get props => [];
}

class HomeLoaded extends HomeState {
  final List<Product> primeProducts;
  final List<Product> comfortProducts;

  HomeLoaded({
    required this.primeProducts,
    required this.comfortProducts,
  });

  @override
  List<Object> get props => [primeProducts, comfortProducts];
}

class HomeError extends HomeState implements BaseStateError {
  @override
  final String title;

  @override
  final String message;

  HomeError({
    required this.title,
    required this.message,
  });

  @override
  List<Object> get props => [message];
}
