// Package imports:
import 'package:app_jspecas/modules/order/domain/entities/order_filters.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_listing_sort.dart';
import 'package:dartz/dartz.dart' show Either;

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_listing.dart';
import 'package:app_jspecas/modules/order/domain/repositories/order_repository.dart';
import 'package:app_jspecas/modules/product/domain/usecases/search_products.dart';

class GetOrders extends UseCase<List<OrderListing>, GetOrdersParams> {
  final OrderRepository repository;

  GetOrders({required this.repository});

  get params => null;

  @override
  Future<Either<Failure, List<OrderListing>>> call(
      GetOrdersParams params) async {
    return await repository.getOrders(
      sellerId: params.sellerId,
      customerId: params.customerId,
      filters: params.filters,
      sortField: params.sortField,
      sortType: params.sortType,
      search: params.search,
      page: params.page,
    );
  }
}

class GetOrdersParams {
  final num? sellerId;
  final num? customerId;
  final OrderFilters? filters;
  final SortField? sortField;
  final SortType? sortType;
  final String? search;
  final int? page;

  GetOrdersParams({
    required this.search,
    required this.sortField,
    required this.sortType,
    this.sellerId,
    this.customerId,
    this.filters,
    this.page,
  });
}
