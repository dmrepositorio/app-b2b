import 'dart:developer';

import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/domain/entities/negotiation.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/presentation/bloc/negotiation_cubit.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/presentation/bloc/negotiation_state.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/presentation/widgets/negotiation_choice_card.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:jslabs_theme/jslabs_theme.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:jslabs_theme/widgets/dialog/base_modal_dialog.dart';
import 'package:jslabs_theme/widgets/primitives/base_button.dart';

class NegotiationSelector extends StatefulWidget {
  const NegotiationSelector({super.key});

  @override
  State<NegotiationSelector> createState() => _NegotiationSelectorState();

  static Future<void> show({
    required BuildContext context,
  }) async {
    if (MaterialTheme.isCompactScreen(context)) {
      await showModalBottomSheet(
        isScrollControlled: true,
        showDragHandle: true,
        context: context,
        builder: (context) {
          return const BaseModalBottomSheet(
            title: 'Forma de Pagamento',
            icon: Icons.monetization_on_outlined,
            child: NegotiationSelector(),
          );
        },
      );
    } else {
      await showDialog(
        context: context,
        builder: (context) {
          return const BaseModalDialog(
            title: 'Forma de Pagamento',
            icon: Icons.monetization_on_outlined,
            child: NegotiationSelector(),
          );
        },
      );
    }
  }
}

class _NegotiationSelectorState extends State<NegotiationSelector> {
  late final NegotiationCubit cubit;

  @override
  void initState() {
    cubit = context.read<NegotiationCubit>();

    if (cubit.negotiations.isEmpty) {
      cubit.loadNegotiations();
    }

    cubit.updateNegotiationIndicator();

    super.initState();
  }

  bool get isB2B => getIt<MenuCubit>().user?.profile?.isB2B ?? false;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NegotiationCubit, NegotiationState>(
      builder: (context, state) {
        log('NegotiationSelector: $state');
        if (state is NegotiationLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }
        if (state is NegotiationEmpty) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.money_off_csred_rounded,
                size: 42,
              ),
              const Gap(8),
              Text(
                'Nenhuma forma de pagamento disponível',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const Gap(8),
              BaseButton(
                expands: false,
                onPressed: () {
                  cubit.loadNegotiations();
                },
                child: Text(
                  'Tentar Novamente',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
                ),
              ),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!MaterialTheme.isCompactScreen(context) && !isB2B) ...[
              ConstrainedBox(
                constraints: const BoxConstraints(
                  maxHeight: 40,
                  maxWidth: 400,
                ),
                child: SearchBar(
                  hintText: 'Pesquisar',
                  backgroundColor: WidgetStatePropertyAll(
                    Theme.of(context).colorScheme.outline,
                  ),
                  elevation: const WidgetStatePropertyAll(0),
                  onChanged: (value) {
                    cubit.searchNegotiationChoiceInstallments(search: value);
                  },
                ),
              ),
              const Gap(8),
            ],
            if (isB2B)
              SizedBox(
                height: 100,
                child: Row(
                  children: cubit.negotiationChoices
                      .mapIndexed((index, negotiationChoice) {
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          left: index == 0 ? 8 : 4,
                          right: index == cubit.negotiationChoices.length - 1
                              ? 8
                              : 4,
                        ),
                        child: NegotiationChoiceCard(
                          negotiationChoice: negotiationChoice,
                          onSelected: (choice) {
                            cubit.selectNegotiationChoice(
                              negotiationChoice: choice,
                            );
                            if (negotiationChoice.installments.length == 1) {
                              Navigator.of(context).pop();
                            }
                          },
                          isSelected: negotiationChoice ==
                              cubit.currentNegotiationChoice,
                          isCompact: false,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              )
            else
              SizedBox(
                height: 50,
                child: AnimatedList.separated(
                  // itemCount: cubit.negotiationChoices.length,
                  initialItemCount: cubit.negotiationChoices.length,
                  scrollDirection: Axis.horizontal,
                  itemBuilder: (context, index, animation) {
                    final negotiationChoice = cubit.negotiationChoices[index];
                    return NegotiationChoiceCard(
                      negotiationChoice: negotiationChoice,
                      onSelected: (choice) {
                        cubit.selectNegotiationChoice(
                          negotiationChoice: choice,
                        );
                        if (negotiationChoice.installments.length == 1) {
                          Navigator.of(context).pop();
                        }
                      },
                      isSelected:
                          negotiationChoice == cubit.currentNegotiationChoice,
                      isCompact: true,
                    );
                  },
                  removedSeparatorBuilder: (context, index, animaton) =>
                      const Gap(8),

                  separatorBuilder: (context, index, animaton) => const Gap(8),
                ),
              ),
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 300),
              crossFadeState: (cubit.showInstallments &&
                      cubit.currentNegotiationChoice != null)
                  ? CrossFadeState.showFirst
                  : CrossFadeState.showSecond,
              layoutBuilder:
                  (topChild, topChildKey, bottomChild, bottomChildKey) =>
                      topChild,
              firstChild: SizedBox(
                height: MaterialTheme.isCompactScreen(context) ? 300 : null,
                child: MaterialTheme.isCompactScreen(context)
                    ? ListView.separated(
                        shrinkWrap: true,
                        itemCount:
                            cubit.currentNegotiationChoice!.installments.length,
                        separatorBuilder: (_, __) => const Divider(),
                        itemBuilder: (context, index) {
                          final negotiation = cubit
                              .currentNegotiationChoice!.installments[index];
                          return ListTile(
                            title: Text(negotiation.description),
                            trailing: getNumberOfInstallments(
                                        negotiation.description) >
                                    0
                                ? Text(
                                    '${getNumberOfInstallments(negotiation.description)}x')
                                : null,
                            selected: negotiation.negotiationId ==
                                cubit.currentNegotiation.negotiationId,
                            onTap: () {
                              cubit.selectNegotiation(negotiation);
                              Navigator.of(context).pop();
                            },
                          );
                        },
                      )
                    : Theme(
                        data: Theme.of(context).copyWith(
                          cardTheme: CardThemeData(
                            elevation: 0,
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                          // hoverColor: Theme.of(context)
                          //     .colorScheme
                          //     .secondaryContainer
                          //     .withOpacity(0.1),
                          iconTheme: IconThemeData(
                            opacity: 1,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        child: Localizations.override(
                          context: context,
                          locale: const Locale('pt', 'BR'),
                          child: SizedBox(
                            width: double.infinity,
                            child: SingleChildScrollView(
                              child: PaginatedDataTable(
                                key: cubit.negotiationTableKey,
                                rowsPerPage: 5,
                                showCheckboxColumn: false,
                                columns: [
                                  DataColumn(
                                    label: Text(
                                      'Descrição',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium!
                                          .copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ),
                                  DataColumn(
                                    headingRowAlignment: MainAxisAlignment.end,
                                    label: Text(
                                      'Parcelas',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium!
                                          .copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ),
                                ],
                                source: NegotiationTableSource(
                                  negotiations: cubit
                                      .currentNegotiationChoice!.installments,
                                  onSelected: (negotiation) {
                                    cubit.selectNegotiation(negotiation);
                                    Navigator.of(context).pop();
                                  },
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
              ),
              secondChild: const SizedBox.shrink(),
            ),
          ],
        );
      },
    );
  }

  int getNumberOfInstallments(String description) {
    final extractedNumbers = description.replaceAll(RegExp(r'[^0-9/]'), '');
    final splitValues = extractedNumbers.split('/');

    final containsBoleto = description.toLowerCase().contains('bol');
    if (containsBoleto && splitValues.length == 1) {
      return 1;
    }
    if (!containsBoleto && splitValues.length == 1) {
      return 0;
    }

    return splitValues.length;
  }
}

class NegotiationTableSource extends DataTableSource {
  final List<Negotiation> negotiations;
  final Function(Negotiation) onSelected;

  NegotiationTableSource({
    required this.negotiations,
    required this.onSelected,
  });

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => negotiations.length;

  @override
  int get selectedRowCount => 0;

  @override
  DataRow getRow(int index) {
    final negotiation = negotiations[index];

    return DataRow.byIndex(
      index: index,
      onSelectChanged: (value) {
        onSelected(negotiation);
      },
      selected: negotiation.negotiationId ==
          getIt<NegotiationCubit>().currentNegotiation.negotiationId,
      cells: [
        DataCell(
          Text(negotiation.description),
        ),
        DataCell(
          Align(
            alignment: Alignment.centerRight,
            child: getNumberOfInstallments(negotiation.description) > 0
                ? Text('${getNumberOfInstallments(negotiation.description)}x')
                : const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }

  int getNumberOfInstallments(String description) {
    final extractedNumbers = description.replaceAll(RegExp(r'[^0-9/]'), '');
    final splitValues = extractedNumbers.split('/');

    final containsBoleto = description.toLowerCase().contains('bol');
    if (containsBoleto && splitValues.length == 1) {
      return 1;
    }
    if (!containsBoleto && splitValues.length == 1) {
      return 0;
    }

    return splitValues.length;
  }
}
