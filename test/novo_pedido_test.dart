import 'dart:io';

import 'package:app_jspecas/modules/sales/data/datasources/draft_local_datasource.dart';
import 'package:app_jspecas/modules/sales/presentation/novo_pedido.dart';
import 'package:app_jspecas/modules/sales/presentation/pages/draft_order_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart'
    show databaseFactoryFfi, sqfliteFfiInit;

/// Só guarda as rotas abertas: a tela do rascunho não precisa ser montada.
class _Rotas extends NavigatorObserver {
  final abertas = <Route<dynamic>>[];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      abertas.add(route);
}

void main() {
  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final pasta = await Directory.systemTemp.createTemp('novo_pedido');
    await databaseFactory.setDatabasesPath(pasta.path);
  });

  testWidgets('novo pedido abre direto o rascunho, sem passo de placa',
      (tester) async {
    final rotas = _Rotas();
    final chave = GlobalKey<NavigatorState>();
    await tester.pumpWidget(MaterialApp(
      navigatorKey: chave,
      navigatorObservers: [rotas],
      home: const SizedBox(),
    ));
    rotas.abertas.clear();

    await tester.runAsync(() async {
      // Dois toques seguidos: só um rascunho e uma tela.
      abrirNovoPedido(chave.currentState!, 49);
      expect(await abrirNovoPedido(chave.currentState!, 49), isFalse);
      for (var i = 0; i < 100 && rotas.abertas.isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    });

    expect(rotas.abertas, hasLength(1));
    final tela = (rotas.abertas.single as MaterialPageRoute)
        .builder(chave.currentContext!) as DraftOrderPage;
    final rascunho =
        await tester.runAsync(() => DraftLocalDatasource().porUuid(tela.uuid));
    expect(rascunho?.codvend, 49);
    expect(rascunho?.itens, isEmpty);
  });
}
