// Dart imports:
// ignore_for_file: prefer_const_constructors

// Dart imports:
import 'dart:developer';

// Flutter imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/data/datasources/local_client.dart';
import 'package:app_jspecas/core/presentation/bloc/theme/theme_cubit.dart';
import 'package:app_jspecas/core/routes/app_router.dart';
import 'package:app_jspecas/core/auth/app_permissions.dart';
import 'package:gap/gap.dart';
import 'package:jslabs_theme/widgets/dialog/base_modal_dialog.dart';
import 'package:jslabs_theme/widgets/primitives/base_card.dart';
import 'package:app_jspecas/core/presentation/widgets/chat/chat_dialog.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:flash/flash.dart';
import 'package:flash/flash_helper.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import 'package:app_jspecas/app.dart';

import 'package:jslabs_theme/widgets/primitives/modals/alerts/custom_bar.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_state.dart';
import 'package:app_jspecas/modules/menu/presentation/widgets/menu_app_version_info.dart';
import 'package:jslabs_theme/widgets/bottom_sheet/base_modal_bottom_sheet.dart';
import 'package:jslabs_theme/widgets/responsive/responsive_builder.dart';

// Project imports:
//import 'package:jslabs_theme/widgets/primitives/base_card.dart';

class MenuPage extends StatelessWidget {
  const MenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MenuCubit>();

    return BlocConsumer<MenuCubit, MenuState>(
      listener: (context, state) async {
        if (state is MenuError) {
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
      builder: (context, state) {
        log('MenuPage: $state, User: ${cubit.user}');

        return Scaffold(
          resizeToAvoidBottomInset: false,
          backgroundColor: SoColor.background,
          body: ResponsiveBuilder(
            desktopChild: Center(
              child: ConstrainedBox(
                constraints:
                    MaterialTheme.getScreenSize(context) != ScreenSize.compact
                        ? const BoxConstraints(
                            maxWidth: 800,
                          )
                        : const BoxConstraints(),
                child: Container(
                  color: SoColor.background,
                  padding: const EdgeInsets.all(20),
                  width: double.infinity,
                  child: _menuOptions(context),
                ),
              ),
            ),
            mobileChild: SingleChildScrollView(
              child: Container(
                color: SoColor.background,
                padding: const EdgeInsets.all(20),
                width: double.infinity,
                child: _menuOptions(context),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _menuOptions(BuildContext context) {
    final cubit = context.read<MenuCubit>();
    final router = GoRouter.of(context);
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: SelectableText(
            'Bem vindo, ${cubit.user?.name ?? ''}',
            style: const TextStyle(
              color: SoColor.ink,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: -.3,
            ),
          ),
        ),
        const SizedBox(height: 22),
        const SizedBox(
          width: double.infinity,
          child: SoSectionLabel('Seus dados'),
        ),
        const SizedBox(height: 2),
        if (getIt<MenuCubit>().user?.profile?.isB2B ?? false) ...[
          const SizedBox(height: 10),
          SoOptionTile(
            icon: Icons.person_outline_outlined,
            title: 'Perfil',
            onTap: () => router.pushRoute(AppRoutes.profile),
          ),
        ],
        if (userCan(AppPermissions.pedidosVer)) ...[
          const SizedBox(height: 10),
          SoOptionTile(
            icon: Icons.list_alt_rounded,
            title: 'Histórico de Pedidos',
            onTap: () {
              router.go(AppRoutes.orders.path);
            },
          ),
        ],
        // Cadastrar parceiro é `clientes.editar`, não `clientes.ver`: quem só
        // consulta a carteira não deve ver o atalho de criar.
        if (cubit.user != null &&
            !(cubit.user!.profile!.isB2B) &&
            userCan(AppPermissions.clientesEditar)) ...[
          const SizedBox(height: 10),
          SoOptionTile(
            icon: Icons.person_add_alt_1_outlined,
            title: 'Cadastro de Parceiros',
            onTap: () async {
              context.pushNamed(
                AppRoutes.customerCreation.name,
                extra: {
                  'fromHome': true,
                },
              );
            },
          ),
        ],
        if (kDebugMode &&
            Helpers.getFlavor()?.name != AppFlavor.production.name) ...[
          const SizedBox(height: 10),
          SoOptionTile(
            icon: Icons.code_rounded,
            title: 'Ferramentas de Desenvolvedor',
            onTap: () {
              if (MaterialTheme.getScreenSize(context) == ScreenSize.compact) {
                showModalBottomSheet(
                  context: context,
                  useRootNavigator: true,
                  showDragHandle: true,
                  builder: (context) {
                    return BaseModalBottomSheet(
                      icon: Icons.code_rounded,
                      title: 'Ferramentas de Desenvolvedor',
                      child: _developerOptions(context),
                    );
                  },
                );
                return;
              }

              showDialog(
                context: context,
                builder: (context) {
                  return BaseModalDialog(
                    icon: Icons.code_rounded,
                    title: 'Ferramentas de Desenvolvedor',
                    maxWidth: 400,
                    child: _developerOptions(context),
                  );
                },
              );
            },
          ),
        ],
        if (getIt<MenuCubit>().user?.profile?.isB2B ?? false) ...[
          const SizedBox(height: 10),
          SoOptionTile(
            icon: Icons.chat,
            title: 'Assistente virtual',
            onTap: () => ChatDialog.show(context),
          ),
        ],
        if (kDebugMode) ...[
          const SizedBox(height: 10),
          SoOptionTile(
            icon: Icons.dark_mode_outlined,
            title: 'Tema Escuro',
            onTap: () async {
              getIt<ThemeCubit>().toggleTheme();
            },
          ),
        ],
        const SizedBox(height: 10),
        SoOptionTile(
          icon: Icons.cancel_outlined,
          title: 'Sair',
          onTap: () async {
            await showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: Text('Aviso'),
                content: Text(
                  'Deseja sair do aplicativo?',
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: const Text('Cancelar'),
                  ),
                  TextButton(
                    onPressed: () async {
                      await cubit.signOut();

                      if (kIsWeb) {
                        router.goNamed(AppRoutes.signIn.name);
                      }
                    },
                    child: const Text('Confirmar'),
                  ),
                ],
              ),
            );
          },
        ),
        MaterialTheme.isCompactScreen(context) ? const Gap(16) : Spacer(),
        const MenuAppVersion(),
      ],
    );
  }

  Widget _developerOptions(BuildContext context) {
    final cubit = context.read<MenuCubit>();
    return Column(
      children: [
        ListTile(
          leading: Icon(
            Icons.delete_forever_outlined,
            color: Theme.of(context).colorScheme.primary,
          ),
          contentPadding: EdgeInsets.zero,
          title: const Text('Limpar Dados'),
          onTap: () {
            cubit.wipeData();
            context.showFlash<bool>(
              duration: const Duration(seconds: 10),
              builder: (context, controller) {
                return FlashBar(
                  controller: controller,
                  position: FlashPosition.top,
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  surfaceTintColor: Theme.of(context).colorScheme.surface,
                  content: const Text(
                    'Dados apagados com sucesso!',
                  ),
                );
              },
            );
          },
        ),
        const SizedBox(height: 16),
        ListTile(
          leading: Icon(
            Icons.info_outline_rounded,
            color: Theme.of(context).colorScheme.primary,
          ),
          title: const Text('Dados Salvos Localmente'),
          contentPadding: EdgeInsets.zero,
          onTap: () {
            if (MaterialTheme.getScreenSize(context) == ScreenSize.compact) {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                useRootNavigator: true,
                showDragHandle: true,
                builder: (context) {
                  return BaseModalBottomSheet(
                    icon: Icons.data_array_outlined,
                    title: 'Dados Salvos Localmente',
                    child: SizedBox(
                      height: MediaQuery.of(context).size.height * 0.5,
                      child: _allData(),
                    ),
                  );
                },
              );
              return;
            }

            showDialog(
              context: context,
              builder: (context) {
                return AlertDialog(
                  title: const Text('Dados Salvos Localmente'),
                  content: ConstrainedBox(
                    constraints: BoxConstraints(
                        maxWidth: MediaQuery.sizeOf(context).width * 0.5),
                    child: _allData(),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _allData() {
    return FutureBuilder(
      future: getIt<LocalClient>().getAllValues<String>(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Text('Erro: ${snapshot.error}');
        }

        if (snapshot.hasData) {
          return BaseCard(
            child: SelectableText(
              snapshot.data.toString(),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: MaterialTheme.getScreenSize(context) ==
                            ScreenSize.compact
                        ? 18
                        : 22,
                  ),
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}
