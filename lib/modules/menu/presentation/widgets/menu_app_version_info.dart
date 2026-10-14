// Flutter imports:
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:package_info_plus/package_info_plus.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';

class MenuAppVersion extends StatelessWidget {
  const MenuAppVersion({super.key});

  @override
  Widget build(BuildContext context) {
    final packageInfo = getIt<PackageInfo>();
    return Column(
      children: [
        Text(
          '${packageInfo.version} (${packageInfo.buildNumber})',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(),
        ),
        if (appFlavorToText != null)
          Text(
            appFlavorToText!,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(),
          ),
      ],
    );
  }

  String? get appFlavorToText {
    switch (Helpers.getFlavor()?.name) {
      case 'development':
        return 'Desenvolvimento';
      case 'staging':
        return 'Homologação';
      default:
        return null;
    }
  }
}
