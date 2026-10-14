import 'package:app_jspecas/modules/company/domain/entities/company.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer.dart';
import 'package:app_jspecas/modules/order/modules/operation/domain/entities/operation.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

enum OrderStatus {
  all,
  confirmed,
  unconfirmed,
  pendingClearances,
  completed;
}

extension OrderStatusExtension on OrderStatus {
  String get name {
    switch (this) {
      case OrderStatus.all:
        return 'Todos';
      case OrderStatus.confirmed:
        return 'Confirmado';
      case OrderStatus.unconfirmed:
        return 'Não Confirmado';
      case OrderStatus.pendingClearances:
        return 'Liberações Pendentes';
      case OrderStatus.completed:
        return 'Confirmado + C/ Liberação';
    }
  }

  String get value {
    switch (this) {
      case OrderStatus.all:
        return 'todos';
      case OrderStatus.confirmed:
        return 'L';
      case OrderStatus.unconfirmed:
        return 'A';
      case OrderStatus.pendingClearances:
        return 'LIB';
      case OrderStatus.completed:
        return 'fechado';
    }
  }
}

class OrderFilters extends Equatable {
  final DateTimeRange? dateRange;
  final OrderStatus status;
  final Operation? operation;
  final Company? company;
  final Customer? customer;

  int get selectedFiltersCount {
    int count = 0;
    if (dateRange != null) count++;
    if (status != OrderStatus.all) count++;
    if (operation != null) count++;
    if (company != null) count++;
    if (customer != null) count++;
    return count;
  }

  const OrderFilters({
    this.dateRange,
    this.status = OrderStatus.all,
    this.operation,
    this.company,
    this.customer,
  });

  @override
  List<Object?> get props => [
        dateRange,
        status,
        operation,
        company,
        customer,
      ];
}
