import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_jspecas/modules/customer/presentation/pages/meus_checkouts_page.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/checkout_sheet.dart';

import 'customers_page_test.dart' show FakeRestClient;

void main() {
  testWidgets('CheckoutSheet envia codparc, codvend, data/hora e observacao',
      (tester) async {
    final client = FakeRestClient(
      postResponse: {
        'id': 1,
        'codparc': 24462,
        'codvend': 414,
        'observacao': 'Cliente recebeu catálogo novo.',
      },
    );

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () {
              CheckoutSheet.mostrar(
                context,
                codparc: 24462,
                codvend: 414,
                nomeCliente: 'A & C PNEUS',
                documentoCliente: '00194945000191',
                cidadeCliente: 'Cacu/GO',
                restClient: client,
              );
            },
            child: const Text('Abrir'),
          ),
        ),
      ),
    ));

    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();

    expect(find.text('Registrar check-out'), findsOneWidget);
    expect(find.textContaining('Cód. 24462'), findsOneWidget);
    expect(find.textContaining('00.194.945/0001-91'), findsOneWidget);

    final campo = tester.widget<TextField>(find.byType(TextField));
    expect(campo.maxLength, 1000);

    await tester.enterText(
        find.byType(TextField), 'Cliente recebeu catálogo novo.');
    await tester.pump();

    await tester.tap(find.text('Fazer check-out'));
    await tester.pumpAndSettle();

    expect(client.calls, hasLength(1));
    expect(client.calls.single, contains('POST /checkouts'));
    expect(client.calls.single, contains('codparc: 24462'));
    expect(client.calls.single, contains('codvend: 414'));
    expect(client.calls.single, contains('Cliente recebeu catálogo novo.'));
    expect(client.calls.single, contains('registrado_em:'));
  });

  testWidgets('MeusCheckoutsPage lista os check-outs do vendedor',
      (tester) async {
    final client = FakeRestClient(getResponses: {
      '/checkouts/seller/414': [
        {
          'id': 10,
          'codparc': 24462,
          'nomeparc': 'A & C PNEUS',
          'cliente_cidade': 'Goiânia/GO',
          'codvend': 414,
          'registrado_em': '2026-11-26T16:30:00.000Z',
          'observacao': 'Pedido fechado e retorno agendado.',
        },
      ],
    });

    await tester.pumpWidget(MaterialApp(
      home: MeusCheckoutsPage(codvend: 414, restClient: client),
    ));
    await tester.pumpAndSettle();

    expect(client.calls.single, contains('/checkouts/seller/414'));
    expect(find.text('A & C PNEUS'), findsOneWidget);
    expect(find.textContaining('Goiânia/GO'), findsOneWidget);
    expect(find.text('Pedido fechado e retorno agendado.'), findsOneWidget);
  });

  testWidgets('MeusCheckoutsPage avisa quando nao ha registros',
      (tester) async {
    final client =
        FakeRestClient(getResponses: {'/checkouts/seller/414': <dynamic>[]});
    await tester.pumpWidget(MaterialApp(
      home: MeusCheckoutsPage(codvend: 414, restClient: client),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Nenhum check-out registrado ainda.'), findsOneWidget);
  });
}
