import 'package:app_jspecas/modules/company/data/models/company_model.dart';
import 'package:app_jspecas/modules/customer/data/models/customer_model.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_filters.dart';
import 'package:app_jspecas/modules/order/modules/operation/data/models/operation_model.dart';
import 'package:flutter/material.dart';

class OrderFiltersModel extends OrderFilters {
  const OrderFiltersModel({
    DateTimeRange? dateRange,
    OrderStatus status = OrderStatus.all,
    OperationModel? operation,
    CompanyModel? company,
    CustomerModel? customer,
  }) : super(
          dateRange: dateRange,
          status: status,
          operation: operation,
          company: company,
          customer: customer,
        );

  factory OrderFiltersModel.fromJson(Map<String, dynamic> json) {
    return OrderFiltersModel(
      dateRange: json['dateRange'] != null
          ? DateTimeRange(
              start: DateTime.parse(json['dateRange']['start']),
              end: DateTime.parse(json['dateRange']['end']),
            )
          : null,
      operation: json['operation'] != null
          ? OperationModel.fromJson(json: json['operation'])
          : null,
      status: OrderStatus.values[json['status']],
      company: json['company'] != null
          ? CompanyModel.fromJson(json: json['company'])
          : null,
      customer: json['customer'] != null
          ? CustomerModel.fromJson(json: json['customer'])
          : null,
    );
  }

  factory OrderFiltersModel.fromEntity({required OrderFilters orderFilters}) {
    return OrderFiltersModel(
      dateRange: orderFilters.dateRange,
      status: orderFilters.status,
      operation: orderFilters.operation != null
          ? OperationModel.fromEntity(operation: orderFilters.operation!)
          : null,
      company: orderFilters.company != null
          ? CompanyModel.fromEntity(company: orderFilters.company!)
          : null,
      customer: orderFilters.customer != null
          ? CustomerModel.fromEntity(customer: orderFilters.customer!)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'dateRange': dateRange != null
          ? {
              'start': dateRange!.start.toIso8601String(),
              'end': dateRange!.end.toIso8601String(),
            }
          : null,
      'status': status.index,
      'operation': operation != null
          ? OperationModel.fromEntity(operation: operation!).toJson()
          : null,
      'company': company != null
          ? CompanyModel.fromEntity(company: company!).toJson()
          : null,
      'customer': customer != null
          ? CustomerModel.fromEntity(customer: customer!).toJson()
          : null,
    };
  }

  OrderFiltersModel? copyWith({
    DateTimeRange? dateRange,
    OrderStatus? status,
    OperationModel? operation,
    CompanyModel? company,
    CustomerModel? customer,
  }) {
    OperationModel? operationToSet;
    CompanyModel? companyToSet;
    CustomerModel? customerToSet;
    if (this.operation != null) {
      operationToSet = OperationModel.fromEntity(operation: this.operation!);
    }
    if (this.company != null) {
      companyToSet = CompanyModel.fromEntity(company: this.company!);
    }
    if (this.customer != null) {
      customerToSet = CustomerModel.fromEntity(customer: this.customer!);
    }
    return OrderFiltersModel(
      dateRange: dateRange ?? this.dateRange,
      status: status ?? this.status,
      operation: operation ?? operationToSet,
      company: company ?? companyToSet,
      customer: customer ?? customerToSet,
    );
  }
}
