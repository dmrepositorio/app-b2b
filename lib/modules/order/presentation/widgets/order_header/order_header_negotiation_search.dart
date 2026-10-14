// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

// Project imports:

import 'package:jslabs_theme/widgets/primitives/base_text_form_field.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/customer/presentation/bloc/customer_selector/customer_selector_states.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/domain/entities/negotiation.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_header/order_header_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_header/order_header_state.dart';
import 'package:jslabs_theme/widgets/bottom_sheet/base_modal_bottom_sheet.dart';

class OrderHeaderNegotiationSearch extends StatefulWidget {
  final Function(Negotiation negotiation)? onNegotiationSelected;

  const OrderHeaderNegotiationSearch({
    super.key,
    this.onNegotiationSelected,
  });

  @override
  State<OrderHeaderNegotiationSearch> createState() =>
      _OrderHeaderNegotiationSearchState();

  static Future<void> show(
    BuildContext context, {
    Function(Negotiation negotiation)? onNegotiationSelected,
  }) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      showDragHandle: true,
      builder: (context) {
        return OrderHeaderNegotiationSearch(
          onNegotiationSelected: onNegotiationSelected,
        );
      },
    );
  }
}

class _OrderHeaderNegotiationSearchState
    extends State<OrderHeaderNegotiationSearch> {
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrderHeaderCubit>();
    final router = GoRouter.of(context);
    return BaseModalBottomSheet(
      title: 'Tipos de Negociação TOP: ${cubit.orderHeader?.operation?.id}',
      icon: MaterialTheme.getScreenSize(context) != ScreenSize.compact
          ? null
          : Icons.attach_money_rounded,
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BaseTextFormField(
              hintText: 'Código ou descrição da negociação',
              prefixIcon: const Icon(
                Icons.search_rounded,
              ),
              controller: cubit.negotiationSearchController,
              onChanged: (value) {
                cubit.onNegotiationSearchChanged(value);
              },
              decoration: BaseTextFormFieldDecorationType.outlined,
            ),
            SizedBox(
              height: MediaQuery.of(context).size.height / 3,
              child: BlocBuilder<OrderHeaderCubit, OrderHeaderState>(
                builder: (context, state) {
                  if (state is OrderHeaderInitial ||
                      cubit.negotiations.isEmpty &&
                          state is! OrderHeaderLoading) {
                    return Center(
                      child: Text(
                        'Nenhum parceiro encontrado.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    );
                  }

                  if (state is CustomerSelectorLoading) {
                    return Center(
                      child: CircularProgressIndicator(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: cubit.negotiations.length,
                    itemBuilder: (context, index) {
                      final negotiation = cubit.negotiations[index];
                      return ListTile(
                        leading: Icon(
                          Helpers.mapNegotiationToIcon(
                            negotiation.subNegotiationId,
                          ),
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        trailing: Icon(
                          negotiation.negotiationId ==
                                  cubit.orderHeader?.negotiation?.negotiationId
                              ? Icons.check_circle_outline_rounded
                              : Icons.radio_button_unchecked_rounded,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        title: Text(
                          '${negotiation.negotiationId} - ${negotiation.description}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        subtitle: Text(
                          negotiation.subNegotiationDescription,
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        onTap: () async {
                          cubit.setNegotiation(
                            negotiation: negotiation,
                          );

                          if (widget.onNegotiationSelected != null) {
                            widget.onNegotiationSelected!(negotiation);
                            return;
                          }

                          router.pop();
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
