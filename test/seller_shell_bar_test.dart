// Abas do shell do vendedor conforme a permissão.
//
// A barra esconde o botão mas NÃO reindexa: o índice de cada aba continua o do
// enum, porque é ele que endereça o IndexedStack e os navigator keys do
// dashboard. Reindexar trocaria a tela debaixo do dedo de quem tem uma aba a
// menos — é isso que o último teste protege.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_jspecas/modules/dashboard/presentation/widgets/seller_shell_bar.dart';

import 'flow_shot.dart';

void main() {
  Widget boot({
    Set<SellerShellTab>? visibleTabs,
    ValueChanged<int>? onSelect,
  }) =>
      MaterialApp(
        home: Scaffold(
          body: SellerShellBar(
            selectedIndex: SellerShellTab.home.index,
            onSelect: onSelect ?? (_) {},
            visibleTabs: visibleTabs,
          ),
        ),
      );

  testWidgets('sem visibleTabs mostra as cinco abas', (tester) async {
    await tester.pumpWidget(boot());

    for (final rotulo in ['Início', 'Clientes', 'Visitas', 'Pedidos', 'Perfil']) {
      expect(find.text(rotulo), findsOneWidget, reason: rotulo);
    }
    await saveFlowShot(tester, 'abas');
  });

  testWidgets('esconde as abas fora da lista', (tester) async {
    await tester.pumpWidget(boot(visibleTabs: {
      SellerShellTab.home,
      SellerShellTab.pedidos,
      SellerShellTab.perfil,
    }));

    expect(find.text('Clientes'), findsNothing);
    expect(find.text('Visitas'), findsNothing);

    expect(find.text('Início'), findsOneWidget);
    expect(find.text('Pedidos'), findsOneWidget);
    expect(find.text('Perfil'), findsOneWidget);
  });

  testWidgets('aba escondida no meio nao desloca o indice das outras',
      (tester) async {
    final tocados = <int>[];

    // Sem "Clientes" (índice 1), "Visitas" fica visualmente em segundo lugar —
    // e ainda assim tem que reportar o índice 2, o do enum.
    await tester.pumpWidget(boot(
      visibleTabs: {
        SellerShellTab.home,
        SellerShellTab.visitas,
        SellerShellTab.pedidos,
        SellerShellTab.perfil,
      },
      onSelect: tocados.add,
    ));

    await tester.tap(find.text('Visitas'));
    await tester.pump();

    expect(tocados, [SellerShellTab.visitas.index]);
    expect(SellerShellTab.visitas.index, 2);
  });
}
