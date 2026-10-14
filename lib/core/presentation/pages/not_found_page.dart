// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import 'package:app_jspecas/core/ui/social_ui.dart';

class NotFoundPage extends StatelessWidget {
  final String title;
  final String message;

  const NotFoundPage({
    super.key,
    this.title = 'Página não encontrada',
    this.message = 'A página que você está tentando acessar não existe.',
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SoColor.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: SoAppear(
                child: SoCard(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      soSocialMark(height: 72),
                      const Gap(22),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: soFontFamily,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -.3,
                          color: SoColor.ink,
                        ),
                      ),
                      const Gap(8),
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: soFontFamily,
                          fontSize: 14,
                          height: 1.45,
                          color: SoColor.muted,
                        ),
                      ),
                      const Gap(22),
                      SoButton(
                        label: 'Página Inicial',
                        icon: Icons.home_outlined,
                        onPressed: () {
                          GoRouter.of(context).go('/');
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
