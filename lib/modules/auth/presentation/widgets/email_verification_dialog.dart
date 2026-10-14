import 'package:jslabs_theme/widgets/dialog/base_modal_dialog.dart';
import 'package:jslabs_theme/widgets/primitives/base_button.dart';
import 'package:jslabs_theme/widgets/primitives/base_pin_text_form_field.dart';
import 'package:jslabs_theme/widgets/primitives/modals/alerts/custom_bar.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/modules/auth/presentation/bloc/sign_in_cubit.dart';
import 'package:app_jspecas/modules/auth/presentation/bloc/sign_in_states.dart';
import 'package:app_jspecas/modules/auth/presentation/widgets/verification_code_resend_button.dart';
import 'package:flash/flash_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:jslabs_theme/widgets/bottom_sheet/base_modal_bottom_sheet.dart';

class EmailVerificationDialog extends StatefulWidget {
  final String message;
  const EmailVerificationDialog({
    super.key,
    required this.message,
  });

  @override
  State<EmailVerificationDialog> createState() =>
      _EmailVerificationDialogState();

  static Future<void> show(
    BuildContext context, {
    required String message,
  }) async {
    if (MaterialTheme.getScreenSize(context) != ScreenSize.compact) {
      await showDialog(
        context: context,
        builder: (context) {
          return EmailVerificationDialog(
            message: message,
          );
        },
      );
      return;
    }

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useRootNavigator: true,
      builder: (context) {
        return EmailVerificationDialog(
          message: message,
        );
      },
    );
  }
}

class _EmailVerificationDialogState extends State<EmailVerificationDialog> {
  late final GlobalKey<FormState> _formKey;
  late final SignInCubit _cubit;

  @override
  void initState() {
    _formKey = GlobalKey<FormState>();
    _cubit = context.read<SignInCubit>();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SignInCubit, SignInState>(
      listener: (context, state) {
        if (state is SignInError && !_cubit.isShowingSnackBar) {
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
        if (state is SignInWarning) {
          context.showFlash<bool>(
            duration: const Duration(seconds: 10),
            builder: (context, controller) {
              return CustomBar(
                title: state.title,
                message: state.message,
                icon: Icons.warning_amber_rounded,
                controller: controller,
                type:
                    state.success ? CustomBarType.success : CustomBarType.error,
              );
            },
          );
        }
      },
      builder: (context, state) {
        if (MaterialTheme.getScreenSize(context) != ScreenSize.compact) {
          return BaseModalDialog(
              icon: Icons.email,
              title: 'Verificação de E-mail',
              maxWidth: MediaQuery.of(context).size.width * 0.3,
              child: _form(context, state));
        }

        return BaseModalBottomSheet(
          icon: Icons.email,
          title: 'Verificação de E-mail',
          child: _form(context, state),
        );
      },
    );
  }

  Widget _form(BuildContext context, SignInState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(widget.message, style: Theme.of(context).textTheme.bodySmall),
        const Gap(12),
        Text(
          'Digite o código de verificação enviado para o seu e-mail',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const Gap(12),
        Form(
          key: _formKey,
          child: BasePinTextFormField(
            length: 6,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Digite o código de verificação';
              }
              if (value.length < 6) {
                return 'Código de verificação inválido';
              }
              return null;
            },
            onChanged: (value) {
              _cubit.setVerificationCode(value);
            },
            onSubmitted: (value) {
              _cubit.setVerificationCode(value);
            },
            onPaste: (value) {
              _cubit.setVerificationCode(value);
            },
          ),
        ),
        Align(
          alignment: Alignment.center,
          child: VerificationCodeResendButton(
            isLoading:
                state is SignInLoading && state.isResendingVerificationCode,
          ),
        ),
        const Gap(20),
        SizedBox(
          height: 60,
          child: BaseButton(
            expands: false,
            onPressed: () async {
              if (_formKey.currentState!.validate()) {
                await _cubit.verifyEmail(
                  onVerified: () {
                    _cubit.clearNewPasswordForm();
                    while (GoRouter.of(context).canPop()) {
                      GoRouter.of(context).pop();
                    }

                    GoRouter.of(context).goNamed(AppRoutes.signIn.name);
                  },
                );
              }
            },
            child: state is SignInLoading && state.isVerifyingEmail
                ? FittedBox(
                    fit: BoxFit.contain,
                    child: CircularProgressIndicator(
                      color: Theme.of(context).colorScheme.surface,
                    ),
                  )
                : Text(
                    'Verificar',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
          ),
        ),
      ],
    );
  }
}
