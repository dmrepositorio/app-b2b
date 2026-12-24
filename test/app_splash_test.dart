import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app_jspecas/core/config/marca.dart';
import 'package:app_jspecas/core/presentation/widgets/app_splash.dart';

import 'flow_shot.dart';

void main() {
  testWidgets('splash mostra o logo e some sozinho', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: AppSplashGate(
          mostrar: true,
          child: Scaffold(body: Text('app por baixo')),
        ),
      ),
    );

    expect(find.text('FORÇA DE VENDAS'), findsOneWidget);
    expect(find.bySemanticsLabel(Marca.nomeCompleto), findsOneWidget);

    // Teste não decodifica asset sozinho; sem isso o print sai sem o logo.
    await tester.runAsync(() => precacheImage(
          const AssetImage(Marca.imagem),
          tester.element(find.byType(AppSplashGate)),
        ));
    await tester.pump(const Duration(milliseconds: 800));
    await saveFlowShot(tester, 'splash', settle: false);

    // Depois da barra cheia o splash some e libera o app embaixo.
    await tester.pumpAndSettle(const Duration(seconds: 2));
    await tester.tap(find.text('app por baixo'));
  });

  testWidgets('splash funciona fora do MaterialApp, como no AppBoot',
      (tester) async {
    await tester.pumpWidget(
      const AppSplashGate(mostrar: true, child: ColoredBox(color: Colors.white)),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('FORÇA DE VENDAS'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 2));
  });
}
