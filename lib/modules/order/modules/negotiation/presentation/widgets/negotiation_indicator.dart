import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/presentation/bloc/negotiation_cubit.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/presentation/bloc/negotiation_state.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/presentation/widgets/negotiation_selector.dart';
import 'package:flash/flash_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:jslabs_theme/widgets/primitives/modals/alerts/custom_bar.dart';

class NegotiationIndicator extends StatefulWidget {
  const NegotiationIndicator({
    super.key,
  });

  @override
  State<NegotiationIndicator> createState() => _NegotiationIndicatorState();
}

class _NegotiationIndicatorState extends State<NegotiationIndicator> {
  late final NegotiationCubit cubit;

  @override
  void initState() {
    cubit = context.read<NegotiationCubit>();

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NegotiationCubit, NegotiationState>(
      listener: (context, state) {
        if (state is NegotiationError) {
          context.showFlash<bool>(
            duration: const Duration(seconds: 10),
            builder: (context, controller) {
              return CustomBar(
                title: 'Erro de Forma de Pagamento',
                message: state.message,
                icon: Icons.warning_amber_rounded,
                controller: controller,
              );
            },
          );
        }
      },
      builder: (context, state) {
        if (cubit.activeOrder == null) {
          return const SizedBox.shrink();
        }

        return InputChip(
          tooltip: 'Forma de Pagamento',
          avatar: state is NegotiationLoading
              ? SizedBox(
                  width: 15,
                  height: 15,
                  child: CircularProgressIndicator(
                    color: Theme.of(context).colorScheme.primary,
                    strokeWidth: 3,
                  ),
                )
              : Helpers.mapNegotiationToPaymentIcon(
                  cubit.currentNegotiation.negotiationId,
                ),
          label: Row(
            children: [
              Text(
                (cubit.currentNegotiation.compactDescription.toLowerCase() ==
                            'fix pay' &&
                        cubit.isB2B)
                    ? 'Cartão'
                    : cubit.currentNegotiation.compactDescription,
              ),
              const Gap(8),
              Icon(
                Icons.expand_more_outlined,
                color: Theme.of(context).colorScheme.primary,
                size: 20,
              ),
            ],
          ),
          onSelected: (_) async {
            if (cubit.activeOrder == null) {
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Atenção'),
                  content: const Text(
                    'Selecione um pedido para alterar a forma de pagamento.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: Navigator.of(context).pop,
                      child: const Text('OK'),
                    ),
                  ],
                ),
              );
              return;
            }
            NegotiationSelector.show(
              context: context,
            );
          },
        );
      },
    );
  }
}
