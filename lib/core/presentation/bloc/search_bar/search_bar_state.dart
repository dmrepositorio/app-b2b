// Package imports:
import 'package:equatable/equatable.dart';

// Project imports:
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_search_history.dart';

abstract class SearchBarState extends Equatable {}

class SearchBarInitial extends SearchBarState {
  @override
  List<Object?> get props => [];
}

class SearchBarLoading extends SearchBarState {
  @override
  List<Object?> get props => [];
}

class SearchBarLoaded extends SearchBarState {
  final String? initialQuery;
  final List<ProductSearchHistory> searchHistory;

  SearchBarLoaded({
    this.initialQuery,
    required this.searchHistory,
  });

  @override
  List<Object?> get props => [initialQuery, searchHistory];
}

class SearchBarError extends SearchBarState implements BaseStateError {
  @override
  final String title;

  @override
  final String message;

  SearchBarError({
    required this.title,
    required this.message,
  });

  @override
  List<Object?> get props => [title, message];
}

class SearchBarWarning extends SearchBarState {
  final String title;
  final String message;
  final ProductSearchHistory? productSearchHistory;

  SearchBarWarning({
    required this.title,
    required this.message,
    this.productSearchHistory,
  });

  @override
  List<Object?> get props => [title, message, productSearchHistory];
}
