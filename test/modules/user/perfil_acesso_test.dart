import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/modules/user/data/datasources/perfil_datasource.dart';
import 'package:app_jspecas/modules/user/presentation/widgets/perfil_acesso.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../flow_shot.dart';

class _RestClientMock implements RestClient {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _PerfilFake extends PerfilDatasource {
  _PerfilFake() : super(restClient: _RestClientMock());
  final chamadas = <List<String>>[];
  String? recusa;

  @override
  Future<void> alterarSenha({required String atual, required String nova}) async {
    chamadas.add([atual, nova]);
    if (recusa != null) {
      throw ServerException(statusCode: 400, title: 'Erro', message: recusa!);
    }
  }
}

Widget _tela(PerfilDatasource ds) => MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: PerfilAcesso(emailAtual: 'vendedor@social.com.br', datasource: ds),
        ),
      ),
    );

void main() {
  testWidgets('troca a senha e mostra a recusa do Sankhya', (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final ds = _PerfilFake();
    await tester.pumpWidget(_tela(ds));
    await saveFlowShot(tester, 'perfil_acesso');

    final campos = find.byType(TextField);
    await tester.enterText(campos.at(1), 'social123');
    await tester.enterText(campos.at(2), 'abcdefgh');
    await tester.enterText(campos.at(3), 'abcdefgX');
    await tester.tap(find.text('Alterar senha').last);
    await tester.pump();
    expect(find.text('A confirmação não confere com a nova senha.'), findsOneWidget);
    expect(ds.chamadas, isEmpty);

    ds.recusa = 'Senha deve conter pelo menos 2 números.';
    await tester.enterText(campos.at(3), 'abcdefgh');
    await tester.tap(find.text('Alterar senha').last);
    await tester.pump();
    await tester.pump();
    expect(find.text('Senha deve conter pelo menos 2 números.'), findsOneWidget);

    ds.recusa = null;
    await tester.enterText(campos.at(2), 'nova4826x');
    await tester.enterText(campos.at(3), 'nova4826x');
    await tester.tap(find.text('Alterar senha').last);
    await tester.pump();
    await tester.pump();
    expect(ds.chamadas.last, ['social123', 'nova4826x']);
    expect(find.textContaining('Senha alterada'), findsOneWidget);
    expect((tester.widget(campos.at(1)) as TextField).controller!.text, isEmpty);
  });
}
