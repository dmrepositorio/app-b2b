import 'package:app_jspecas/modules/stock/data/datasources/catalog_local_datasource.dart';
import 'package:app_jspecas/modules/stock/data/datasources/catalog_sync.dart';
import 'package:app_jspecas/modules/user/presentation/widgets/atualizar_carga.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../customers_page_test.dart' show FakeRestClient;

class _SyncFake extends CatalogSync {
  DateTime? ultima;
  final chamadas = <String>[];

  _SyncFake(this.ultima)
      : super(restClient: FakeRestClient(), local: CatalogLocalDatasource());

  @override
  Future<DateTime?> ultimaCarga() async => ultima;

  @override
  Future<void> completa({
    required int codemp,
    int? codvend,
    void Function(SyncProgress)? aoProgredir,
  }) async {
    chamadas.add('completa:$codvend');
    ultima = DateTime(2026, 11, 17, 10, 30);
  }

  @override
  Future<void> complementar({
    required int codemp,
    int? codvend,
    void Function(SyncProgress)? aoProgredir,
  }) async {
    chamadas.add('complementar:$codvend');
  }
}

Widget _tela(CatalogSync sync) => MaterialApp(
      home: Scaffold(
        body: AtualizarCarga(codemp: 1, codvend: 377, sync: sync),
      ),
    );

void main() {
  testWidgets('sem carga, baixa tudo com a carteira do vendedor',
      (tester) async {
    final sync = _SyncFake(null);
    await tester.pumpWidget(_tela(sync));
    await tester.pumpAndSettle();

    expect(
      find.textContaining(
          RegExp('atualizar estoque/clientes', caseSensitive: false)),
      findsOneWidget,
    );
    await tester.tap(find.text('Baixar tudo'));
    await tester.pumpAndSettle();

    expect(sync.chamadas, ['completa:377']);
    expect(find.text('Estoque e clientes atualizados.'), findsOneWidget);
    expect(find.textContaining('17/11/2026'), findsOneWidget);
  });

  testWidgets('com carga, atualiza só o que mudou', (tester) async {
    final sync = _SyncFake(DateTime(2026, 11, 16, 8));
    await tester.pumpWidget(_tela(sync));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Atualizar o que mudou'));
    await tester.pumpAndSettle();

    expect(sync.chamadas, ['complementar:377']);
  });
}
