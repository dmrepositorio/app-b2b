// Package imports:
import 'package:equatable/equatable.dart';

// Project imports:
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer.dart';
import 'package:app_jspecas/modules/shipping/domain/entities/shipping_option.dart';

abstract class CustomerSelectorState extends Equatable {}

class CustomerSelectorInitial extends CustomerSelectorState {
  @override
  List<Object> get props => [];
}

class CustomerSelectorLoading extends CustomerSelectorState {
  @override
  List<Object> get props => [];
}

class CustomerSelectorLoaded extends CustomerSelectorState {
  final Customer? customer;
  final List<ShippingOption> shippingOptions;
  final List<Customer>? customers;
  final ShippingOption? selectedShippingOption;
  final bool changeCustomer;

  CustomerSelectorLoaded({
    this.customer,
    this.customers,
    required this.shippingOptions,
    this.selectedShippingOption,
    this.changeCustomer = false,
  });

  @override
  List<Object?> get props => [
        customer,
        customers,
        shippingOptions,
        selectedShippingOption,
        changeCustomer,
      ];
}

// class CustomerSelectorPending extends CustomerSelectorState {
//   final Customer? oldCustomer;
//   final ShippingOption? oldShippingOption;
//   final bool isUserError;

//   CustomerSelectorPending({
//     this.oldCustomer,
//     this.oldShippingOption,
//     this.isUserError = false,
//   });

//   @override
//   List<Object?> get props => [
//         oldCustomer,
//         oldShippingOption,
//       ];
// }

class CustomerSelectorError extends CustomerSelectorState
    implements BaseStateError {
  @override
  final String title;

  @override
  final String message;

  CustomerSelectorError({
    required this.title,
    required this.message,
  });

  @override
  List<Object> get props => [title, message];
}

class CustomerSelectorWarning extends CustomerSelectorState
    implements BaseStateError {
  @override
  final String title;

  @override
  final String message;

  CustomerSelectorWarning({
    required this.title,
    required this.message,
  });

  @override
  List<Object> get props => [title, message];
}
