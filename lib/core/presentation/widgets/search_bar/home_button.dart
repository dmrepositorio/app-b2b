// Flutter imports:
import 'package:app_jspecas/core/config/marca.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:go_router/go_router.dart';

// Project imports:
import 'package:app_jspecas/app.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:jslabs_theme/themes/theme.dart';

class HomeButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const HomeButton({
    super.key,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final router = GoRouter.of(context);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () {
            if (onPressed != null) {
              onPressed!();
              return;
            }
            router.go(AppRoutes.home.path);
          },
          child: Padding(
            padding: MaterialTheme.getScreenSize(context) != ScreenSize.compact
                ? const EdgeInsets.all(8.0)
                : EdgeInsets.zero,
            child: Hero(
              tag: 'app_logo',
              child: Image.asset(
                Marca.imagemBarra,
                width:
                    MaterialTheme.getScreenSize(context) == ScreenSize.compact
                        ? 100
                        : 140,
              ),
            ),
          ),
        ),
        if (Helpers.getFlavor()?.name == AppFlavor.development.name)
          _getIndicator('Desenvolvimento', context: context)
        else if (Helpers.getFlavor()?.name == AppFlavor.staging.name)
          _getIndicator('Homologação', context: context)
      ],
    );
  }

  Widget _getIndicator(String flavor, {required BuildContext context}) {
    if (MaterialTheme.getScreenSize(context) != ScreenSize.compact) {
      return Positioned(
        bottom: 2,
        right: flavor == 'Desenvolvimento' ? -28 : -10,
        child: Text(
          flavor,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.red,
                fontSize: 16,
              ),
        ),
      );
    }

    return Positioned(
      bottom: -6,
      right: -20,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 4,
          vertical: 2,
        ),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          flavor,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Colors.white,
                fontSize: 11.5,
              ),
        ),
      ),
    );
  }
}
