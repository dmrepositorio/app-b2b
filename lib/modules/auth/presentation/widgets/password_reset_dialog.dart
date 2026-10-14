import 'package:jslabs_theme/widgets/dialog/base_modal_dialog.dart';
import 'package:jslabs_theme/widgets/primitives/base_button.dart';
import 'package:jslabs_theme/widgets/primitives/base_pin_text_form_field.dart';
import 'package:jslabs_theme/widgets/primitives/modals/alerts/custom_bar.dart';
import 'package:jslabs_theme/widgets/responsive/responsive_flexible.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/core/utils/validators.dart';
import 'package:app_jspecas/modules/auth/presentation/bloc/sign_in_cubit.dart';
import 'package:app_jspecas/modules/auth/presentation/bloc/sign_in_states.dart';
import 'package:app_jspecas/modules/auth/presentation/widgets/password_creation_input_field.dart';
import 'package:app_jspecas/modules/auth/presentation/widgets/verification_code_resend_button.dart';
import 'package:flash/flash_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:jslabs_theme/widgets/bottom_sheet/base_modal_bottom_sheet.dart';

class PasswordResetDialog extends StatefulWidget {
  final int userId;
  final String message;

  const PasswordResetDialog({
    super.key,
    required this.userId,
    required this.message,
  });

  static Future<void> show(
    BuildContext context, {
    required int userId,
    required String message,
  }) async {
    if (MaterialTheme.getScreenSize(context) != ScreenSize.compact) {
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return PasswordResetDialog(
            userId: userId,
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
      isDismissible: false,
      useRootNavigator: true,
      builder: (context) {
        return PasswordResetDialog(
          userId: userId,
          message: message,
        );
      },
    );
  }

  @override
  PasswordResetDialogState createState() => PasswordResetDialogState();
}

class PasswordResetDialogState extends State<PasswordResetDialog> {
  String buttonText = 'Confirmar';

  late final SignInCubit _cubit;

  @override
  void initState() {
    _cubit = context.read<SignInCubit>();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SignInCubit, SignInState>(
      listener: (context, state) {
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
            title: 'Alterar Senha',
            maxWidth: MediaQuery.of(context).size.width * 0.3,
            closeButton: true,
            child: _form(context, state),
          );
        }

        return BaseModalBottomSheet(
          icon: Icons.email,
          title: 'Alterar Senha',
          closeButton: true,
          child: _form(context, state),
        );
      },
    );
  }

  Widget _form(BuildContext context, SignInState state) {
    return Form(
      key: _cubit.newPasswordFormKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(widget.message, style: Theme.of(context).textTheme.bodySmall),
          const Gap(12),
          Text(
            'Digite o código de verificação enviado para o seu e-mail',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const Gap(12),
          BasePinTextFormField(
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
          const Gap(20),
          Align(
            alignment: Alignment.center,
            child: VerificationCodeResendButton(
              isLoading:
                  state is SignInLoading && state.isResendingVerificationCode,
            ),
          ),
          const Gap(20),
          ResponsiveFlexible(
            child: PasswordCreationInputField(
              labelText: 'Nova senha',
              hintText: 'Digite a nova senha',
              validator: (value) {
                return Validators.password(
                  value,
                  minLength: 8,
                );
              },
              controller: _cubit.newPasswordController,
              onChanged: (value) {
                _cubit.setNewPassword(value);
              },
              onFieldSubmitted: (value) {
                _cubit.setNewPassword(value);
              },
            ),
          ),
          const Gap(20),
          ResponsiveFlexible(
            child: PasswordCreationInputField(
              labelText: 'Confirme a nova senha',
              hintText: 'Digite a nova senha novamente',
              validator: (value) {
                return Validators.password(
                  value,
                  previousPassword: _cubit.newPasswordController.text,
                  minLength: 8,
                );
              },
              controller: _cubit.confirmPasswordController,
              onChanged: (value) {
                _cubit.setConfirmPassword(value);
              },
              onFieldSubmitted: (value) async {
                _cubit.setConfirmPassword(value);

                if (_cubit.newPasswordFormKey.currentState!.validate()) {
                  await _cubit.createExternalUser();
                }
              },
            ),
          ),
          const Gap(20),
          SizedBox(
            height: 60,
            child: BaseButton(
              child: state is SignInLoading &&
                      !state.isResendingVerificationCode
                  ? FittedBox(
                      fit: BoxFit.scaleDown,
                      child: CircularProgressIndicator(
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
                    )
                  : Text(
                      'Criar conta',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
              onPressed: () async {
                if (_cubit.newPasswordFormKey.currentState!.validate()) {
                  await _cubit.resetPassword(
                    userId: widget.userId,
                    onReset: () {
                      _cubit.clearNewPasswordForm();
                      while (GoRouter.of(context).canPop()) {
                        GoRouter.of(context).pop();
                      }

                      GoRouter.of(context).goNamed(AppRoutes.signIn.name);
                    },
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
