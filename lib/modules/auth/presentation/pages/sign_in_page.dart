// Dart imports:
import 'dart:developer';

// Flutter imports:
import 'package:app_jspecas/core/config/marca.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/core/utils/validators.dart';
import 'package:app_jspecas/modules/auth/presentation/bloc/sign_in_cubit.dart';
import 'package:app_jspecas/modules/auth/presentation/bloc/sign_in_states.dart';
import 'package:app_jspecas/modules/auth/presentation/widgets/access_mode_sheet.dart';
import 'package:app_jspecas/modules/auth/presentation/widgets/password_reset_dialog.dart';
import 'package:app_jspecas/modules/user/domain/entities/user_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:brasil_fields/brasil_fields.dart';
import 'package:flash/flash.dart';
import 'package:flash/flash_helper.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:jslabs_theme/widgets/primitives/modals/alerts/custom_bar.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  @override
  Widget build(BuildContext context) {
    return Theme(
      data: soDarkLoginTheme(),
      child: Scaffold(
        backgroundColor: SoColor.loginBg,
        resizeToAvoidBottomInset: true,
        body: BlocConsumer<SignInCubit, SignInState>(
          listener: (context, state) {
            if (state is SignInError) {
              WidgetsBinding.instance.addPostFrameCallback((_) async {
                // A tela pode ter saído antes do quadro seguinte (login
                // trocou de rota); sem isso o Navigator.of quebrava.
                if (!mounted || !context.mounted) return;
                await context.showFlash<bool>(
                  duration: const Duration(seconds: 8),
                  builder: (context, controller) => _topFlash(
                    context,
                    controller,
                    title: state.title,
                    message: state.message,
                  ),
                );
              });
            }

            if (state is SignInVerification) {
              WidgetsBinding.instance.addPostFrameCallback((_) async {
                // A tela pode ter saído antes do quadro seguinte (login
                // trocou de rota); sem isso o Navigator.of quebrava.
                if (!mounted || !context.mounted) return;
                await context.showFlash<bool>(
                  duration: const Duration(seconds: 8),
                  builder: (context, controller) => _topFlash(
                    context,
                    controller,
                    message: state.message,
                  ),
                );
              });
            }

            if (state is SignInResetPassword) {
              PasswordResetDialog.show(
                context,
                userId: state.userId,
                message: state.message,
              );
            }

            if (state is SignInAwaitingAccessMode) {
              WidgetsBinding.instance.addPostFrameCallback((_) async {
                if (!mounted) return;
                final cubit = context.read<SignInCubit>();
                final mode = await AccessModeSheet.show(
                  context: context,
                  options: state.options,
                  userName: state.user.fullName ?? state.user.name,
                );
                if (!mounted) return;
                if (mode == null) {
                  cubit.cancelAccessModeSelection();
                  return;
                }
                await cubit.confirmAccessMode(mode, user: state.user);
              });
            }

            if (state is SignInSuccess) {
              // Sessão que caiu volta para a tela onde o vendedor estava.
              final voltar =
                  GoRouterState.of(context).uri.queryParameters['voltar'];
              if (voltar != null &&
                  voltar.startsWith('/') &&
                  !voltar.startsWith(AppRoutes.signIn.path)) {
                context.go(voltar);
                return;
              }
              log('Success going to dashboard');
              context.go(AppRoutes.dashboard.path);
            }
          },
          builder: (context, state) {
            return GestureDetector(
              onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
              behavior: HitTestBehavior.translucent,
              child: Stack(
                children: [
                  // Brilho laranja no canto superior direito do topo escuro.
                  Positioned(
                    right: -140,
                    top: -60,
                    width: 380,
                    height: 380,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            SoColor.primary.withValues(alpha: .3),
                            SoColor.primary.withValues(alpha: 0),
                          ],
                          stops: const [0, .7],
                        ),
                      ),
                    ),
                  ),
                  CustomScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    slivers: [
                      const SliverToBoxAdapter(child: _Hero()),
                      SliverToBoxAdapter(child: _form(context, state)),
                      // O branco do painel vai até o fim da tela e o rodapé
                      // fica embaixo, como o `margin-top: auto` do design.
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: ColoredBox(
                          color: SoColor.card,
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: _HelpFooter(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _form(BuildContext context, SignInState state) {
    final cubit = context.read<SignInCubit>();
    final isSeller = cubit.isSeller;
    final passwordVisible = state is SignInLoaded && state.isPasswordVisible;
    final loading = state is SignInLoading &&
        !state.isResendingVerificationCode &&
        !state.isVerifyingEmail;

    const inputStyle = TextStyle(fontSize: 15, color: SoColor.ink);
    InputDecoration decoration(String hint) =>
        soLoginInputDecoration(hint: hint).copyWith(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          hintStyle: const TextStyle(fontSize: 15, color: SoColor.neutral400),
        );

    return Container(
      margin: const EdgeInsets.only(top: 28),
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
      decoration: const BoxDecoration(
        color: SoColor.card,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(SoRadius.sheet),
        ),
      ),
      child: Form(
        key: cubit.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Entrar',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                letterSpacing: -.3,
                color: SoColor.ink,
                height: 1.2,
              ),
            ),
            const Gap(4),
            const Text(
              'Acesse a Força de Vendas ${Marca.nome}.',
              style: TextStyle(fontSize: 14, color: SoColor.muted),
            ),
            const Gap(18),
            _FieldLabel(isSeller ? 'Usuário' : 'CNPJ'),
            const Gap(8),
            TextFormField(
              key: ValueKey(isSeller ? 'seller' : 'b2b'),
              controller: cubit.usernameController,
              validator: isSeller ? Validators.empty : Validators.cnpj,
              maxLines: 1,
              keyboardType:
                  isSeller ? TextInputType.text : TextInputType.number,
              inputFormatters: isSeller
                  ? null
                  : [
                      FilteringTextInputFormatter.digitsOnly,
                      CnpjInputFormatter(),
                    ],
              textInputAction: TextInputAction.next,
              onChanged: cubit.setUsername,
              style: inputStyle,
              cursorColor: SoColor.primary,
              decoration:
                  decoration(isSeller ? 'Seu usuário' : '00.000.000/0000-00'),
            ),
            const Gap(18),
            const _FieldLabel('Senha'),
            const Gap(8),
            TextFormField(
              controller: cubit.passwordController,
              obscureText: !passwordVisible,
              validator: Validators.empty,
              maxLines: 1,
              textInputAction: TextInputAction.done,
              onChanged: cubit.setPassword,
              onFieldSubmitted: (_) => _submit(context),
              style: inputStyle,
              cursorColor: SoColor.primary,
              decoration: decoration('Sua senha').copyWith(
                suffixIcon: IconButton(
                  onPressed: cubit.showPassword,
                  icon: Icon(
                    passwordVisible
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: SoColor.muted,
                    size: 22,
                  ),
                ),
              ),
            ),
            const Gap(18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: _SellerCheck(
                    value: isSeller,
                    onChanged: loading
                        ? null
                        : (seller) {
                            cubit.usernameController.clear();
                            cubit.setUsername('');
                            cubit.saveUserType(
                              userType: seller ? UserType.seller : UserType.b2b,
                            );
                          },
                  ),
                ),
                const Gap(12),
                GestureDetector(
                  onTap: loading ? null : () => _forgotPassword(context),
                  child: const Text(
                    'Esqueci a senha',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: SoColor.primary,
                    ),
                  ),
                ),
              ],
            ),
            const Gap(24),
            SoButton(
              label: 'Entrar',
              loading: loading,
              onPressed: loading ? null : () => _submit(context),
            ),
            const Gap(18),
            SoButton(
              label: 'Criar conta PJ',
              variant: SoButtonVariant.outline,
              onPressed: () => context.go(AppRoutes.signUp.path),
            ),
            if (Helpers.showDevLoginShortcut) ...[
              const Gap(8),
              SoButton(
                label: isSeller
                    ? 'Preencher vendedor (teste)'
                    : 'Preencher empresa (teste)',
                variant: SoButtonVariant.ghost,
                onPressed: cubit.fillDevLogin,
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// A recuperação de senha da API é por CNPJ (cgccpf); vendedor(a) não tem
  /// esse caminho pelo app.
  Future<void> _forgotPassword(BuildContext context) async {
    final cubit = context.read<SignInCubit>();
    if (!cubit.isSeller) {
      await cubit.requestPasswordReset();
      return;
    }
    await context.showFlash<bool>(
      duration: const Duration(seconds: 8),
      builder: (context, controller) => _topFlash(
        context,
        controller,
        title: 'Aviso',
        message: 'Para recuperar a senha de vendedor(a), fale com o suporte.',
      ),
    );
  }

  Future<void> _submit(BuildContext context) async {
    final cubit = context.read<SignInCubit>();
    if (!cubit.formKey.currentState!.validate()) return;
    await cubit.signIn();
  }

  Widget _topFlash(
    BuildContext context,
    FlashController<Object?> controller, {
    String? title,
    required String message,
  }) {
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).viewPadding.top + 8,
          left: 12,
          right: 12,
        ),
        child: Flash(
          controller: controller,
          position: FlashPosition.top,
          dismissDirections: FlashDismissDirection.values,
          child: CustomBar(
            title: title,
            message: message,
            icon: Icons.warning_amber_rounded,
            controller: controller,
          ),
        ),
      ),
    );
  }
}

/// Topo escuro: abas do app, rótulo, título e subtítulo.
class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    return const SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, 16, 24, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _HeroPill(label: Marca.ramo),
                _HeroPill(label: 'Força de Vendas', active: true),
              ],
            ),
            Gap(28),
            Text(
              'FORÇA DE VENDAS',
              style: TextStyle(
                fontSize: 11,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w600,
                color: SoColor.neutral400,
              ),
            ),
            Gap(10),
            Text(
              'Pedidos e carteira\nna palma da mão.',
              style: TextStyle(
                fontSize: 30,
                height: 1.1,
                fontWeight: FontWeight.w700,
                letterSpacing: -.5,
                color: SoColor.onPrimary,
              ),
            ),
            Gap(10),
            Text(
              Marca.chamada,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: Color(0xFFA1A1AA),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroPill extends StatelessWidget {
  final String label;
  final bool active;

  const _HeroPill({required this.label, this.active = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      decoration: ShapeDecoration(
        color: active ? SoColor.primary : null,
        shape: StadiumBorder(
          side: active
              ? BorderSide.none
              : const BorderSide(color: Color(0x47FFFFFF)),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: SoColor.onPrimary,
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: SoColor.ink,
        ),
      );
}

/// Caixa "Sou vendedor(a)": marcada = vendedor; desmarcada = empresa (CNPJ).
class _SellerCheck extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;

  const _SellerCheck({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: value,
      label: 'Sou vendedor(a)',
      child: InkWell(
        onTap: onChanged == null ? null : () => onChanged!(!value),
        borderRadius: BorderRadius.circular(6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: value ? SoColor.primary : SoColor.card,
                borderRadius: BorderRadius.circular(6),
                border: value
                    ? null
                    : Border.all(color: SoColor.neutral300, width: 1.5),
              ),
              child: value
                  ? const Icon(Icons.check_rounded,
                      size: 16, color: SoColor.onPrimary)
                  : null,
            ),
            const Gap(10),
            const Flexible(
              child: Text(
                'Sou vendedor(a)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: SoColor.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HelpFooter extends StatelessWidget {
  const _HelpFooter();

  static const _phone = Marca.telefone;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        top: 20,
        bottom: 36 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Wrap(
        alignment: WrapAlignment.center,
        children: [
          const Text(
            'Precisa de ajuda? ',
            style: TextStyle(fontSize: 12, color: SoColor.neutral400),
          ),
          GestureDetector(
            onTap: () => launchUrl(
              Uri(scheme: 'tel', path: _phone.replaceAll(RegExp(r'\D'), '')),
            ),
            child: const Text(
              _phone,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: SoColor.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
