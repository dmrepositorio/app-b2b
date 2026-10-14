// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:app_jspecas/core/ui/social_ui.dart';

/// Abas do shell do vendedor — ordem fixa bate com o [IndexedStack] do dashboard.
enum SellerShellTab {
  home,
  clientes,
  visitas,
  pedidos,
  perfil;

  static const int count = 5;
}

/// Barra de abas branca do design ([SoFooter]). Estado vem só de
/// [selectedIndex]; o FAB fica com o dashboard, que o faz flutuar acima dela.
class SellerShellBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  /// Abas que esta conta pode ver. Nulo = todas.
  ///
  /// Só esconde o botão: o índice de cada aba continua o do enum, porque é ele
  /// que endereça o IndexedStack e os navigator keys do dashboard. Reindexar
  /// aqui trocaria a tela debaixo do dedo de quem tem uma aba a menos.
  final Set<SellerShellTab>? visibleTabs;

  const SellerShellBar({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
    this.visibleTabs,
  });

  static const _items = <(IconData, String)>[
    (Icons.home_rounded, 'Início'),
    (Icons.group_outlined, 'Clientes'),
    (Icons.event_outlined, 'Visitas'),
    (Icons.receipt_long_outlined, 'Pedidos'),
    (Icons.person_outline_rounded, 'Perfil'),
  ];

  @override
  Widget build(BuildContext context) {
    final index = selectedIndex.clamp(0, SellerShellTab.count - 1);

    return SoFooter(
      items: [
        for (var i = 0; i < _items.length; i++)
          if (visibleTabs == null ||
              visibleTabs!.contains(SellerShellTab.values[i]))
            SoFooterItem(
              id: SellerShellTab.values[i].name,
              icon: _items[i].$1,
              label: _items[i].$2,
              active: index == i,
              onTap: () => onSelect(i),
            ),
      ],
    );
  }
}
