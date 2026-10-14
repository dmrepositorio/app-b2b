import 'package:app_jspecas/core/presentation/widgets/so_chrome_scaffold.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/core/routes/so_route_chrome.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';
import 'package:app_jspecas/modules/user/presentation/widgets/account_exclusion_form.dart';
import 'package:flutter/material.dart';

class AccountExclusionPage extends StatelessWidget {
  const AccountExclusionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SoChromeScaffold(
      spec: soChromeFor(name: AppRoutes.accountExclusion.name),
      backgroundColor: SoColor.background,
      body: const AccountExclusionForm(),
    );
  }
}
