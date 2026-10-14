// Flutter imports:

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:app_jspecas/modules/customer/domain/entities/customer.dart';
import 'package:app_jspecas/modules/customer/presentation/bloc/customer_selector/customer_selector_states.dart';

class CustomerIndicatorText extends StatelessWidget {
  final CustomerSelectorState state;

  const CustomerIndicatorText({
    super.key,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    Customer? customer;

    if (state is CustomerSelectorInitial) {
      customer = null;
      return Text(
        'Selecione um cliente',
        style: Theme.of(context).textTheme.bodySmall,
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
      return Text(
        'Erro ao carregar cliente',
        style: Theme.of(context).textTheme.bodySmall,
      );
    }
    if (state is CustomerSelectorLoading || customer == null) {
      return Text(
        'Carregando cliente...',
        style: Theme.of(context).textTheme.bodySmall,
      );
    }

    return Expanded(
      child: RichText(
        overflow: TextOverflow.ellipsis,
        textScaler: MediaQuery.of(context).textScaler,
        text: TextSpan(
          children: [
            TextSpan(
              text: 'Parceiro:  ',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
            TextSpan(
              text: customer.name,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
