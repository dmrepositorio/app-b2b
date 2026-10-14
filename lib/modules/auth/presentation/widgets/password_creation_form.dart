import 'dart:developer';

import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/core/utils/validators.dart';
import 'package:app_jspecas/modules/auth/presentation/bloc/sign_in_cubit.dart';
import 'package:app_jspecas/modules/auth/presentation/bloc/sign_in_states.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_selector/customer_creator/so_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

class PasswordCreationForm extends StatefulWidget {
  final EdgeInsets? padding;
  final bool showCloseButton;
  const PasswordCreationForm({
    super.key,
    this.padding,
    this.showCloseButton = true,
  });

  @override
  State<PasswordCreationForm> createState() => _PasswordCreationFormState();
}

class _PasswordCreationFormState extends State<PasswordCreationForm> {
  late final SignInCubit _cubit;
  late final GoRouter _router;
  bool _newPasswordVisible = false;
  bool _confirmPasswordVisible = false;

  @override
  void initState() {
    _cubit = context.read<SignInCubit>();
    _router = getIt<GoRouter>();
    super.initState();
  }

  Future<void> _showHasValueInNewPasswordForm() async {
    return await showDialog(
      context: context,
      useRootNavigator: true,
      builder: (context) {
        return SoDialog(
          title: 'Aviso',
          message:
              'Existem valores no formulário de nova senha. Deseja descartá-los?',
          cancelLabel: 'Não',
          onCancel: () {
            _router.pop();
          },
          confirmLabel: 'Sim',
          onConfirm: () {
            _router.pop();
            _cubit.clearNewPasswordForm();
            _router.pop();
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SignInCubit, SignInState>(
      builder: (context, state) {
        // if (MaterialTheme.getScreenSize(context) == ScreenSize.compact) {
        //   return BaseModalBottomSheet(
        //     icon: Icons.warning_amber_rounded,
        //     title: 'Cadastro já existente',
        //     child: _form(),
        //   );
        // }

        return PopScope(
          canPop: !_cubit.hasValueInNewPasswordForm,
          onPopInvokedWithResult: (didPop, result) async {
            if (_cubit.hasValueInNewPasswordForm) {
              if (Navigator.of(context).canPop()) {
                log('Can pop');
                await _showHasValueInNewPasswordForm();
              }
            }
          },
          child: MaterialTheme.getScreenSize(context) == ScreenSize.compact
              ? _form(state)
              : _form(state),
        );
      },
    );
  }

  Widget _form(SignInState state) {
    return Form(
      key: _cubit.newPasswordFormKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SoLabeledField(
            label: 'Nova senha',
            child: TextFormField(
              controller: _cubit.newPasswordController,
              obscureText: !_newPasswordVisible,
              maxLines: 1,
              style: soFieldTextStyle,
              cursorColor: SoColor.primary,
              textInputAction: TextInputAction.next,
              decoration: soFieldDecoration(
                hint: 'Digite a nova senha',
                suffix: _visibilityButton(
                  visible: _newPasswordVisible,
                  onPressed: () => setState(
                    () => _newPasswordVisible = !_newPasswordVisible,
                  ),
                ),
              ),
              validator: (value) {
                return Validators.password(
                  value,
                  minLength: 8,
                );
              },
              onChanged: (value) {
                _cubit.setNewPassword(value);
              },
              onFieldSubmitted: (value) {
                _cubit.setNewPassword(value);
              },
            ),
          ),
          const Gap(18),
          SoLabeledField(
            label: 'Confirme a nova senha',
            child: TextFormField(
              controller: _cubit.confirmPasswordController,
              obscureText: !_confirmPasswordVisible,
              maxLines: 1,
              style: soFieldTextStyle,
              cursorColor: SoColor.primary,
              textInputAction: TextInputAction.done,
              decoration: soFieldDecoration(
                hint: 'Digite a nova senha novamente',
                suffix: _visibilityButton(
                  visible: _confirmPasswordVisible,
                  onPressed: () => setState(
                    () => _confirmPasswordVisible = !_confirmPasswordVisible,
                  ),
                ),
              ),
              validator: (value) {
                return Validators.password(
                  value,
                  previousPassword: _cubit.newPasswordController.text,
                  minLength: 8,
                );
              },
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
          const Gap(24),
          SoButton(
            label: 'Criar conta',
            loading: state is SignInLoading,
            onPressed: () async {
              if (_cubit.newPasswordFormKey.currentState!.validate()) {
                await _cubit.createExternalUser();
              }
              _cubit.clearNewPasswordForm();
            },
          ),
        ],
      ),
    );
  }

  Widget _visibilityButton({
    required bool visible,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      tooltip: visible ? 'Ocultar senha' : 'Mostrar senha',
      onPressed: onPressed,
      icon: Icon(
        visible ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        color: SoColor.muted,
        size: 22,
      ),
    );
  }
}
