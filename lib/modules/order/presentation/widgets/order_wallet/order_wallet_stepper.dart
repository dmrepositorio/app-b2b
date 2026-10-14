// Flutter imports:
import 'package:jslabs_theme/widgets/responsive/responsive_expandable.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:easy_stepper/easy_stepper.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

// Project imports:
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_state.dart';

class OrderWalletStepper extends StatefulWidget {
  final List<Widget>? actions;

  const OrderWalletStepper({
    super.key,
    this.actions,
  });

  @override
  State<OrderWalletStepper> createState() => _OrderWalletStepperState();
}

class _OrderWalletStepperState extends State<OrderWalletStepper> {
  late final OrderWalletCubit cubit;

  @override
  void initState() {
    super.initState();
    cubit = context.read<OrderWalletCubit>();
    cubit.changeStage(
      cubit.orderStage.filteredIndex,
      loadOrder: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OrderWalletCubit, OrderWalletState>(
      builder: (context, state) {
        // if (state is OrderWalletInitial) {
        //   cubit.changeStage(0);
        // }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (MaterialTheme.getScreenSize(context) != ScreenSize.compact) ...[
              const Gap(22),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SelectableText(
                        cubit.orderTitle,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const Gap(8),
                      AnimatedRotation(
                        alignment: Alignment.center,
                        duration: const Duration(milliseconds: 300),
                        turns: state is OrderWalletLoading ? -1 : 0,
                        child: IconButton(
                          icon: const Icon(
                            Icons.replay_rounded,
                          ),
                          onPressed: () async {
                            if (state is OrderWalletLoading) {
                              return;
                            }
                            await cubit.loadOrder(
                                orderId: cubit.activeOrder?.id);
                          },
                        ),
                      ),
                    ],
                  ),
                  if (widget.actions != null) ...[
                    const Gap(8),
                    Row(
                      children: widget.actions!,
                    ),
                  ],
                ],
              ),
              const Spacer(),
            ],
            ResponsiveExpandable(
              expands: MaterialTheme.getScreenSize(context) ==
                      ScreenSize.compact ||
                  MaterialTheme.getScreenSize(context) == ScreenSize.expanded,
              child: EasyStepper(
                showTitle: false,
                padding: const EdgeInsets.all(0),
                showLoadingAnimation: false,
                enableStepTapping: true,
                onStepReached: (step) {
                  // if (step >= cubit.stepperIndex) {
                  //   return;
                  // }

                  cubit.changeStage(step);
                },
                direction: Axis.horizontal,
                internalPadding: 4,
                activeStepBackgroundColor:
                    Theme.of(context).colorScheme.secondary,
                unreachedStepBackgroundColor:
                    Theme.of(context).colorScheme.outline,
                finishedStepBackgroundColor:
                    Theme.of(context).colorScheme.secondary,
                finishedStepIconColor: Theme.of(context).colorScheme.surface,
                activeStepIconColor: Theme.of(context).colorScheme.surface,
                steppingEnabled: true,
                showStepBorder: false,
                titlesAreLargerThanSteps: false,
                lineStyle: LineStyle(
                  lineThickness: 4,
                  lineType: LineType.normal,
                  defaultLineColor: Theme.of(context).colorScheme.outline,
                  finishedLineColor: Theme.of(context).colorScheme.secondary,
                  lineLength:
                      MaterialTheme.getScreenSize(context) != ScreenSize.compact
                          ? 130
                          : 40,
                ),
                activeStep: cubit.stagesFiltered
                    .firstWhere(
                      (s) => s.stage == cubit.orderStage,
                      orElse: () => cubit.stagesFiltered.first,
                    )
                    .index,
                steps: cubit.stagesFiltered
                    .map(
                      (stepType) => EasyStep(
                        // this controls whether the user can skip steps or not
                        // enabled: cubit.stepperIndex >= stepType.index,
                        lineText: MaterialTheme.getScreenSize(context) !=
                                ScreenSize.compact
                            ? stepType.stage.title
                            : null,
                        activeIcon: Icon(
                          stepType.stage.icon,
                          size: 9,
                        ),
                        icon: Icon(
                          stepType.stage.icon,
                          size: 9,
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
        );
      },
    );
  }
}
