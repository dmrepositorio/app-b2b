import 'package:app_jspecas/core/routes/app_router.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/core/routes/so_route_chrome.dart';
import 'package:app_jspecas/core/presentation/widgets/so_chrome_scaffold.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/user/presentation/widgets/account_exclusion_form.dart';
import 'package:app_jspecas/modules/user/presentation/widgets/atualizar_carga.dart';
import 'package:app_jspecas/modules/user/presentation/widgets/perfil_acesso.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:jslabs_theme/themes/theme.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    if (MaterialTheme.isCompactScreen(context)) {
      return SoChromeScaffold(
        spec: soChromeFor(name: AppRoutes.profile.name),
        backgroundColor: SoColor.background,
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: _form(context),
        ),
      );
    }

    return Scaffold(
      backgroundColor: SoColor.background,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: _form(context),
        ),
      ),
    );
  }

  Widget _form(BuildContext context) {
    final menuCubit = context.read<MenuCubit>();
    // Vendedor troca e-mail e senha (do ERP) aqui; os dados só se leem.
    final vendedor = menuCubit.user?.profile?.isB2B == false;
    return SoCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!MaterialTheme.isCompactScreen(context)) ...[
            const SizedBox(
              width: double.infinity,
              child: SelectableText(
                'Perfil',
                style: TextStyle(
                  color: SoColor.ink,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -.3,
                ),
              ),
            ),
            const Gap(16),
          ],
          const SizedBox(
            width: double.infinity,
            child: SoSectionLabel('Seus dados'),
          ),
          const Gap(16),
          TextFormField(
            initialValue: menuCubit.user?.name ?? 'Não informado',
            readOnly: true,
            decoration: soInputDecoration(label: 'Nome'),
          ),
          const Gap(16),
          TextFormField(
            initialValue: menuCubit.user?.fullName ?? 'Não informado',
            readOnly: true,
            decoration: soInputDecoration(label: 'Nome Completo'),
          ),
          const Gap(16),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue:
                      menuCubit.user?.id.toString() ?? 'Não informado',
                  readOnly: true,
                  decoration: soInputDecoration(label: 'Código'),
                ),
              ),
              if (!vendedor) ...[
                const Gap(16),
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    initialValue: menuCubit.user?.email ?? 'Não informado',
                    readOnly: true,
                    decoration: soInputDecoration(label: 'E-mail'),
                  ),
                ),
              ],
            ],
          ),
          const Gap(16),
          TextFormField(
            initialValue:
                '${menuCubit.user?.company?.id} - ${menuCubit.user?.company?.shortName}',
            readOnly: true,
            decoration: soInputDecoration(label: 'Empresa'),
          ),
          if (vendedor) ...[
            const Gap(24),
            PerfilAcesso(emailAtual: menuCubit.user?.email),
            const Gap(24),
            AtualizarCarga(
              codemp: menuCubit.user?.company?.id.toInt() ?? 1,
              codvend: menuCubit.user?.sellerId?.toInt(),
            ),
          ],
          const Gap(16),
          Align(
            alignment: MaterialTheme.isCompactScreen(context)
                ? Alignment.center
                : Alignment.centerRight,
            child: SoButton(
              label: 'Solicitar exclusão de conta',
              variant: SoButtonVariant.ghost,
              height: 40,
              onPressed: () {
                if (MaterialTheme.isCompactScreen(context)) {
                  GoRouter.of(context).pushRoute(AppRoutes.accountExclusion);
                  return;
                }

                AccountExclusionForm.show(context);
              },
            ),
          ),
        ],
      ),
    );
  }
}
