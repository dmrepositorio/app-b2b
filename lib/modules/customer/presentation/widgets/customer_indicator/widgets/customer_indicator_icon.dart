// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:app_jspecas/modules/customer/domain/entities/customer.dart';
import 'package:app_jspecas/modules/customer/presentation/bloc/customer_selector/customer_selector_states.dart';

// Package imports:

class CustomerIndicatorIcon extends StatelessWidget {
  final CustomerSelectorState state;

  const CustomerIndicatorIcon({
    super.key,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    Customer? customer;

    if (state is CustomerSelectorInitial) {
      customer = null;
      return SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(
          color: Theme.of(context).colorScheme.primary,
          strokeWidth: 2,
        ),
      );
    }

    if (state is CustomerSelectorLoaded) {
      customer = (state as CustomerSelectorLoaded).customer;
    }

    // if (state is CustomerSelectorPending &&
    //     (state as CustomerSelectorPending).oldCustomer != null) {
    //   customer = (state as CustomerSelectorPending).oldCustomer;
    // }

    if (state is CustomerSelectorError) {
      return Icon(
        Icons.warning_amber_rounded,
        color: Theme.of(context).colorScheme.primary,
        size: 20,
      );
    }

    if (state is CustomerSelectorLoading || customer == null) {
      return SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(
          color: Theme.of(context).colorScheme.primary,
          strokeWidth: 2,
        ),
      );
    }

    return Icon(
      Icons.expand_more_rounded,
      color: Theme.of(context).colorScheme.primary,
      size: 20,
    );
  }
}
