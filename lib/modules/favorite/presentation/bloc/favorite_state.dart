import 'package:app_jspecas/modules/product/domain/entities/product.dart';
import 'package:equatable/equatable.dart';

abstract interface class FavoriteState extends Equatable {}

class FavoriteInitial extends FavoriteState {
  FavoriteInitial();

  @override
  List<Object> get props => [];
}

class FavoriteLoading extends FavoriteState {
  FavoriteLoading();

  @override
  List<Object> get props => [];
}

class FavoriteLoaded extends FavoriteState {
  final List<Product> products;

  FavoriteLoaded({
    required this.products,
  });

  @override
  List<Object> get props => [products];
}

class FavoriteError extends FavoriteState {
  final String message;

  FavoriteError({
    required this.message,
  });

  @override
  List<Object> get props => [message];
}

class FavoriteEmpty extends FavoriteState {
  FavoriteEmpty();

  @override
  List<Object> get props => [];
}
