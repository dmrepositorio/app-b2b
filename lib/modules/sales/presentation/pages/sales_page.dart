// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:gap/gap.dart';

// Project imports:
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_check_in_card.dart';
import 'package:app_jspecas/core/auth/app_permissions.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';

class SalesPage extends StatelessWidget {
  const SalesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      // Topo vem do shell (root_page + so_route_chrome): sem AppBar aqui.
      child: Scaffold(
        backgroundColor: SoColor.background,
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SoSectionLabel('Roteiro de Vendas'),
              const Gap(12),
              // O card é o ponto de entrada do check-in com foto. Sem a
              // permissão ele sai: a API recusa o POST, e um card que só
              // devolve erro não ajuda ninguém.
              if (userCan(AppPermissions.checkinRegistrar))
                const CustomerCheckInCard(),
            ],
          ),
        ),
      ),
    );
  }
}
