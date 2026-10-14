// Package imports:
import 'package:app_jspecas/modules/company/domain/entities/company.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_filters.dart';
import 'package:equatable/equatable.dart';

// Project imports:
import 'package:app_jspecas/modules/order/domain/entities/order_listing.dart';

abstract interface class OrdersState extends Equatable {}

class OrdersInitial extends OrdersState {
  @override
  List<Object?> get props => [];
}

class OrdersLoading extends OrdersState {
  final bool showLoading;
  final List<OrderListing> oldOrders;

  OrdersLoading({
    this.showLoading = false,
    this.oldOrders = const [],
  });

  @override
  List<Object?> get props => [showLoading, oldOrders];
}

class OrdersUpdated extends OrdersState {
  final String? selectedStatus;
  final String? selectedTop;
  final Company? selectedCompany;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? selectedSearchFilter;
  final String? search;

  OrdersUpdated({
    this.selectedStatus,
    this.selectedTop,
    this.selectedCompany,
    this.startDate,
    this.endDate,
    this.selectedSearchFilter,
    this.search,
  });

  @override
  List<Object?> get props => [
        selectedStatus,
        selectedTop,
        selectedCompany,
        endDate,
        selectedSearchFilter,
        search,
      ];
}

class OrdersLoaded extends OrdersState {
  final List<OrderListing> orders;
  final OrderFilters? filters;

  OrdersLoaded({
    required this.orders,
    this.filters,
  });

  @override
  List<Object?> get props => [
        orders,
        filters,
      ];
}

class OrdersError extends OrdersState {
  final String message;

  OrdersError({required this.message});

  @override
  List<Object?> get props => [message];
}
