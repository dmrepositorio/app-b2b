import 'package:app_jspecas/core/config/marca.dart';
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:jslabs_theme/widgets/primitives/base_circular_loading_indicator.dart';
import 'package:jslabs_theme/widgets/primitives/modals/alerts/custom_bar.dart';
import 'package:jslabs_theme/widgets/responsive/responsive_builder.dart';
import 'package:app_jspecas/modules/home/modules/content/presentation/bloc/home_content_cubit.dart';
import 'package:app_jspecas/modules/home/modules/content/presentation/bloc/home_content_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:flash/flash_helper.dart';

class HomeContentPage extends StatelessWidget {
  const HomeContentPage({super.key});

  @override
  Widget build(BuildContext context) {
    final HomeContentCubit cubit = getIt();
    return BlocConsumer<HomeContentCubit, HomeContentState>(
      builder: (context, state) {
        if (state is HomeContentLoading) {
          return const BaseCircularLoadingIndicator();
        }

        if (state is HomeContentLoaded) {
          return Scaffold(
            backgroundColor: SoColor.background,
            body: Center(
              child: ConstrainedBox(
                constraints:
                    MaterialTheme.getScreenSize(context) != ScreenSize.compact
                        ? const BoxConstraints(
                            maxWidth: 1400,
                          )
                        : const BoxConstraints(),
                child: ListView(
                  key: const PageStorageKey('HomeListView'),
                  children: [
                    const Gap(8),
                    ResponsiveBuilder(
                      mobileChild: Column(
                        children: [
                          ...cubit.homeComponents,
                        ],
                      ),
                      desktopChild: Column(
                        children: [
                          ...cubit.homeComponentsWeb,
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        if (state is HomeContentError || state is HomeContentEmpty) {
          return Scaffold(
            backgroundColor: SoColor.background,
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: SoAppear(
                child: SoCard(
                  padding: const EdgeInsets.all(24),
                  child: SizedBox(
                    width: double.infinity,
                    child: Column(
                      children: [
                        soSocialMark(),
                        const Gap(22),
                        const Text(
                          'Bem-vindo(a) à Força de Vendas ${Marca.nome}.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: soFontFamily,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -.3,
                            color: SoColor.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }

        return Container();
      },
      listener: (context, state) async {
        if (state is HomeContentError) {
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
      },
    );
  }
}
