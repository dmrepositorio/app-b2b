// Flutter imports:
import 'package:app_jspecas/modules/home/modules/content/presentation/pages/home_content_page.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:flash/flash_helper.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/base_error_refresh_display.dart';
import 'package:jslabs_theme/widgets/primitives/modals/alerts/custom_bar.dart';
import 'package:app_jspecas/modules/home/presentation/bloc/home_cubit.dart';
import 'package:app_jspecas/modules/home/presentation/bloc/home_state.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<HomeCubit, HomeState>(
      listener: (context, state) async {
        if (state is HomeError) {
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
      builder: (context, state) {
        if (state is HomeError && state is! HomeLoading) {
          return BaseErrorRefreshDisplay(
            message: 'Erro ao carregar tela inicial',
            onConfirm: () async {
              // await cubit.loadCategories();
              // await cubit.loadAllProducts();
            },
          );
        }

        return const HomeContentPage();
      },
    );
  }
}
