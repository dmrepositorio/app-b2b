import 'package:app_jspecas/core/ui/social_ui.dart';
import 'package:jslabs_theme/widgets/primitives/modals/alerts/custom_bar.dart';
import 'package:jslabs_theme/widgets/responsive/responsive_center.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer.dart';
import 'package:app_jspecas/modules/customer/presentation/bloc/customer_creator/customer_creator_cubit.dart';
import 'package:app_jspecas/modules/customer/presentation/bloc/customer_creator/customer_creator_state.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_selector/customer_creator/so_form_field.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_selector/customer_creator/stages/address/customer_creator_address.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_selector/customer_creator/stages/details/customer_creator_details.dart';
import 'package:flash/flash_helper.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

class CustomerCreationForm extends StatelessWidget {
  final EdgeInsets? padding;
  final bool showTitle;
  final bool centerForm;
  final bool autoFill;
  final bool enforceMaxWidth;
  final PersonType? enforcePersonType;
  final VoidCallback? onCreated;
  final String buttonText;
  final bool isCard;

  const CustomerCreationForm({
    super.key,
    this.padding,
    this.showTitle = true,
    this.centerForm = true,
    this.autoFill = false,
    this.enforceMaxWidth = true,
    this.enforcePersonType,
    this.onCreated,
    this.buttonText = 'Salvar Parceiro',
    this.isCard = true,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CustomerCreatorCubit>();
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
      if (state is CustomerCreatorWarning && state.isSignUp) {
        await showDialog(
          context: context,
          builder: (context) {
            return SoDialog(
              title: state.title,
              message: state.message,
              confirmLabel: 'Ok',
              onConfirm: () {
                if (state.shouldRedirect) {
                  cubit.clearFields();
                  cubit.clearCustomer();
                  while (GoRouter.of(context).canPop()) {
                    GoRouter.of(context).pop();
                  }

                  GoRouter.of(context).goNamed(AppRoutes.signIn.name);

                  return;
                }

                GoRouter.of(context).pop();
              },
            );
          },
        ).then((value) {
          if (state.shouldRedirect) {
            cubit.clearFields();
            cubit.clearCustomer();
            if (!context.mounted) return;
            while (GoRouter.of(context).canPop()) {
              GoRouter.of(context).pop();
            }

            GoRouter.of(context).goNamed(AppRoutes.signIn.name);
          }
        });
      }
    }, builder: (context, state) {
      return ResponsiveCenter(
        shouldCenter: centerForm,
        child: Padding(
          padding: padding ??
              const EdgeInsets.symmetric(
                horizontal: 22,
              ),
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: enforceMaxWidth
                  ? MaterialTheme.getScreenSize(context) != ScreenSize.compact
                      ? const BoxConstraints(
                          maxWidth: 600,
                        )
                      : const BoxConstraints()
                  : const BoxConstraints(),
              child: Padding(
                padding: MaterialTheme.getScreenSize(context) !=
                            ScreenSize.compact &&
                        kIsWeb
                    ? const EdgeInsets.only(right: 13)
                    : const EdgeInsets.all(0),
                child: (isCard &&
                        MaterialTheme.getScreenSize(context) !=
                            ScreenSize.compact)
                    ? SoCard(
                        padding: const EdgeInsets.all(24),
                        child: _form(context, state),
                      )
                    : _form(context, state),
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _form(BuildContext context, CustomerCreatorState state) {
    final cubit = context.read<CustomerCreatorCubit>();
    return Column(
      children: [
        if (showTitle) const Gap(22),
        CustomerCreatorDetails(
          showTitle: showTitle,
          autoFill: autoFill,
          enforcePersonType: enforcePersonType,
        ),
        const Gap(16),
        const CustomerCreatorAddress(),
        const Gap(18),
        Align(
          alignment: Alignment.centerRight,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 400,
            ),
            child: SizedBox(
              width: double.infinity,
              child: SoButton(
                label: buttonText,
                loading: state is CustomerCreatorLoading,
                onPressed: () async {
                  if (!cubit.validateForms()) return;

                  await cubit.saveCustomer(
                    personTypeToEnforce: enforcePersonType,
                  );

                  if (onCreated != null && state is! CustomerCreatorError) {
                    onCreated!();
                  }
                },
              ),
            ),
          ),
        ),
        const Gap(22),
      ],
    );
  }
}
