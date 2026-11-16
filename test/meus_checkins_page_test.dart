import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_jspecas/modules/customer/presentation/pages/meus_checkins_page.dart';

import 'customers_page_test.dart' show FakeRestClient;
import 'flow_shot.dart';

void main() {
  testWidgets('lista os check-ins do vendedor com local e justificativa',
      (tester) async {
    // Resposta real de GET /checkins/seller/414 (produção, 16/11).
    final client = FakeRestClient(getResponses: {
      '/checkins/seller/414': [
        {
          'codchk': 4146,
          'codparc': 24462,
          'nomeparc': 'A & C PNEUS',
          'codvend': 414,
          'registrado_em': '2026-11-16T16:00:48',
          'distancia_metros': 1541458,
          'validado': false,
          'justificativa': 'Teste.',
        },
        {
          'codchk': 4032,
          'codparc': 10056,
          'nomeparc': 'LONA CONSTRUTORA ',
          'codvend': 414,
          'registrado_em': '2026-11-12T10:53:55',
          'distancia_metros': 12,
          'validado': true,
          'justificativa': null,
        },
      ],
    });

    await tester.pumpWidget(MaterialApp(
      home: MeusCheckinsPage(codvend: 414, restClient: client),
    ));
    await tester.pumpAndSettle();
    await saveFlowShot(tester, 'meus_checkins');

    expect(client.calls.single, contains('/checkins/seller/414'));
    expect(find.text('A & C PNEUS'), findsOneWidget);
    expect(find.text('LONA CONSTRUTORA'), findsOneWidget);
    expect(find.text('Justificado'), findsOneWidget);
    expect(find.text('No local'), findsOneWidget);
    expect(find.textContaining('1541,5 km do cliente'), findsOneWidget);
    expect(find.textContaining('12 m do cliente'), findsOneWidget);
    expect(find.text('Teste.'), findsOneWidget);
  });

  testWidgets('sem check-ins avisa', (tester) async {
    final client =
        FakeRestClient(getResponses: {'/checkins/seller/414': <dynamic>[]});
    await tester.pumpWidget(MaterialApp(
      home: MeusCheckinsPage(codvend: 414, restClient: client),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Nenhum check-in registrado ainda.'), findsOneWidget);
  });
}
