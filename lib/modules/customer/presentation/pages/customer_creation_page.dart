// Flutter imports:

import 'dart:developer';

import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:jslabs_theme/widgets/primitives/modals/alerts/custom_bar.dart';
import 'package:app_jspecas/core/routes/so_route_chrome.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/modules/customer/presentation/bloc/customer_creator/customer_creator_cubit.dart';
import 'package:app_jspecas/modules/customer/presentation/bloc/customer_creator/customer_creator_state.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_selector/customer_creator/customer_creation_form.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_selector/customer_creator/so_form_field.dart';
// Package imports:
import 'package:flash/flash_helper.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CustomerCreationPage extends StatelessWidget {
  final bool fromHome;
  const CustomerCreationPage({
    super.key,
    this.fromHome = false,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CustomerCreatorCubit>();
    final spec = soChromeFor(name: AppRoutes.customerCreation.name);
    return BlocConsumer<CustomerCreatorCubit, CustomerCreatorState>(
      listener: (context, state) async {
        if (state is CustomerCreatorError) {
          context.showFlash<bool>(
            duration: const Duration(seconds: 10),
            builder: (context, controller) {
              return CustomBar(
                title: state.title,
                message: state.message,
                icon: Icons.warning_amber_rounded,
                controller: controller,
              );
            },
          );
        }

        if (state is CustomerCreatorWarning && !state.isSignUp) {
          await showDialog(
            context: context,
            builder: (context) {
              return PopScope(
                onPopInvokedWithResult: (didPop, result) async {
                  if (didPop) {
                    cubit.clearFields();
                  }
                },
                child: SoDialog(
                  title: state.title,
                  message: state.message,
                  cancelLabel: 'Cancelar',
                  onCancel: () {
                    cubit.clearCustomer();
                    Navigator.of(context).pop();
                  },
                  confirmLabel: 'Selecionar',
                  onConfirm: () {
                    cubit.clearFields();
                    if (fromHome) {
                      while (Navigator.of(context).canPop()) {
                        Navigator.of(context).pop();
                      }
                      return;
                    }
                    while (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    }
                  },
                ),
              );
            },
          );
        }

        if (state is CustomerCreatorSuccess && state.created) {
          if (!context.mounted) return;
          context.showFlash<bool>(
            duration: const Duration(seconds: 2),
            builder: (context, controller) {
              return CustomBar(
                type: CustomBarType.success,
                title: 'Parceiro criado com sucesso!',
                message:
                    'O parceiro foi criado com sucesso e já está disponível para ser selecionado.',
                icon: Icons.check_circle_rounded,
                controller: controller,
              );
            },
          );
          cubit.clearFields();
          if (fromHome) {
            while (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            }
            return;
          }

          if (MaterialTheme.getScreenSize(context) == ScreenSize.compact) {
            Navigator.of(context).pop(); // Close the creator modal
            Navigator.of(context).pop(); // Close the selector modal
            return;
          }
        }
      },
      builder: (context, state) {
        return PopScope(
          canPop: !(cubit.hasCustomerDetail || cubit.hasCustomerAddress),
          onPopInvokedWithResult: (didPop, result) async {
            if ((cubit.hasCustomerDetail || cubit.hasCustomerAddress) &&
                Helpers.getCurrentUrlPath(context) != AppRoutes.menu.path) {
              log(Helpers.getCurrentUrlPath(context).toString());
              WidgetsBinding.instance.addPostFrameCallback((_) async {
                await showDialog(
                  context: context,
                  builder: (context) {
                    return SoDialog(
                      title: 'Cancelar',
                      message: 'Deseja cancelar a criação do parceiro?',
                      cancelLabel: 'Não',
                      onCancel: () {
                        Navigator.of(context).pop();
                      },
                      confirmLabel: 'Sim',
                      onConfirm: () {
                        cubit.clearFields();
                        if (fromHome) {
                          while (Navigator.of(context).canPop()) {
                            Navigator.of(context).pop();
                          }
                          return;
                        }
                        Navigator.of(context).pop(); // Close the dialog
                        Navigator.of(context).pop(); // Close the creator modal
                        Navigator.of(context).pop(); // Close the selector modal
                      },
                    );
                  },
                );
              });
            }
          },
          child: Scaffold(
            backgroundColor: SoColor.background,
            appBar: MaterialTheme.getScreenSize(context) != ScreenSize.compact
                ? null
                : SoHeader(
                    title: spec.title,
                    kind: spec.kind,
                    showBack: spec.showBack,
                    onBack: () async {
                      if (cubit.hasCustomerDetail || cubit.hasCustomerAddress) {
                        await showDialog(
                          context: context,
                          builder: (context) {
                            return SoDialog(
                              title: 'Cancelar',
                              message: 'Deseja cancelar a criação do parceiro?',
                              cancelLabel: 'Não',
                              onCancel: () {
                                Navigator.of(context).pop();
                              },
                              confirmLabel: 'Sim',
                              onConfirm: () {
                                cubit.clearFields();
                                if (fromHome) {
                                  while (Navigator.of(context).canPop()) {
                                    Navigator.of(context).pop();
                                  }
                                  return;
                                }
                                Navigator.of(context).pop(); // Close the dialog
                                Navigator.of(context)
                                    .pop(); // Close the creator modal
                                Navigator.of(context)
                                    .pop(); // Close the selector modal
                              },
                            );
                          },
                        );
                      } else {
                        Navigator.of(context).pop();
                      }
                    },
                  ),
            body: Padding(
              padding: (MaterialTheme.isCompactScreen(context) && kIsWeb)
                  ? const EdgeInsets.all(22.0)
                  : const EdgeInsets.all(0.0),
              child: const CustomerCreationForm(
                padding: EdgeInsets.symmetric(
                  horizontal: 22,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
