import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:jslabs_theme/widgets/primitives/modals/alerts/custom_bar.dart';
import 'package:app_jspecas/core/routes/app_router.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/core/routes/so_route_chrome.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/modules/auth/presentation/bloc/sign_in_cubit.dart';
import 'package:app_jspecas/modules/auth/presentation/bloc/sign_in_states.dart';
import 'package:app_jspecas/modules/auth/presentation/widgets/sign_up_shell.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer.dart';
import 'package:app_jspecas/modules/customer/presentation/bloc/customer_creator/customer_creator_cubit.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_selector/customer_creator/customer_creation_form.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_selector/customer_creator/so_form_field.dart';
import 'package:flash/flash_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class SignUpPage extends StatelessWidget {
  const SignUpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<SignInCubit, SignInState>(
      listener: (context, state) {
        if (state is SignInError) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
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
          });
        }
      },
      child: SignUpShell(
        title: soChromeFor(name: AppRoutes.signUp.name).title,
        subtitle: 'Informe o CNPJ da empresa para começar.',
        onBack: () => _confirmCancel(context),
        child: _form(context),
      ),
    );
  }

  /// "Deseja cancelar o cadastro?" — limpa o que foi digitado e volta (ou
  /// vai ao login quando não há para onde voltar).
  Future<void> _confirmCancel(BuildContext context) async {
    final customerCreatorCubit = getIt<CustomerCreatorCubit>();
    // Em tela larga o cancelar também limpava o formulário de senha e o
    // login; no celular, não. Mantido como era.
    final wide = MaterialTheme.getScreenSize(context) != ScreenSize.compact;
    await showDialog(
      context: context,
      builder: (context) {
        return SoDialog(
          title: 'Cancelar',
          message: 'Deseja cancelar o cadastro?',
          cancelLabel: 'Não',
          onCancel: () {
            GoRouter.of(context).pop();
          },
          confirmLabel: 'Sim',
          onConfirm: () {
            customerCreatorCubit.clearFields();
            customerCreatorCubit.clearCustomer();
            if (wide) {
              getIt<SignInCubit>()
                ..clearNewPasswordForm()
                ..clear();
            }
            GoRouter.of(context).pop();
            if (GoRouter.of(context).canPop()) {
              GoRouter.of(context).pop();
            } else {
              GoRouter.of(context).goToRoute(AppRoutes.signIn);
            }
          },
        );
      },
    );
  }

  Widget _form(BuildContext context) {
    final signInCubit = context.read<SignInCubit>();
    return CustomerCreationForm(
      showTitle: false,
      centerForm: false,
      autoFill: true,
      padding: EdgeInsets.zero,
      enforceMaxWidth: false,
      enforcePersonType: PersonType.legal,
      buttonText: 'Próximo',
      isCard: false,
      onCreated: () async {
        await signInCubit.setIsCreatingAccount(true);
        if (!context.mounted) return;
        signInCubit.clear();
        GoRouter.of(context).pushRoute(AppRoutes.password);
      },
    );
  }
}
