import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Salva um PNG da tela do teste quando `FLOW_SHOT_DIR` está definido —
/// é como se compara o app com o design sem precisar de aparelho:
///
///   FLOW_SHOT_DIR=/tmp/shots flutter test
///
/// Sem a variável não faz nada, e o teste roda como sempre.
///
/// `settle: false` fotografa sem esperar as animações acabarem — para telas
/// em que a animação muda o que se quer ver (o splash some ao terminar).
Future<void> saveFlowShot(
  WidgetTester tester,
  String nome, {
  bool settle = true,
}) async {
  final pasta = Platform.environment['FLOW_SHOT_DIR'];
  if (pasta == null || pasta.isEmpty) return;

  await _carregarFontes();
  // Mesmo tamanho das telas do design (390x844), em 2x.
  tester.view
    ..physicalSize = const Size(780, 1688)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  // Avisa o motor que as fontes mudaram: sem isso o texto já medido segue
  // em Ahem.
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    'flutter/system',
    const JSONMessageCodec().encodeMessage({'type': 'fontsChange'}),
    (_) {},
  );
  settle ? await tester.pumpAndSettle() : await tester.pump();

  final raiz = tester.binding.renderViews.first;
  final camada = raiz.debugLayer! as OffsetLayer;
  // A camada raiz já vem escalada pela densidade: captura no tamanho físico.
  final tamanho = raiz.size * tester.view.devicePixelRatio;

  await tester.runAsync(() async {
    final imagem = await camada.toImage(Offset.zero & tamanho);
    final png = await imagem.toByteData(format: ui.ImageByteFormat.png);
    await Directory(pasta).create(recursive: true);
    await File('$pasta/$nome.png').writeAsBytes(png!.buffer.asUint8List());
  });
}

var _fontesCarregadas = false;

/// O teste usa a fonte Ahem (quadradinhos). Para o print sair legível,
/// carrega a fonte do app e a dos ícones.
Future<void> _carregarFontes() async {
  if (_fontesCarregadas) return;
  _fontesCarregadas = true;

  // Também como Roboto: é a fonte padrão do tema nos testes que não usam o
  // tema do app.
  for (final familia in ['InstrumentSans', 'Roboto']) {
    final loader = FontLoader(familia);
    for (final peso in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      loader.addFont(_ler('assets/fonts/InstrumentSans-$peso.ttf'));
    }
    await loader.load();
  }

  final flutter = Platform.environment['FLUTTER_ROOT'] ??
      File(Platform.resolvedExecutable).parent.parent.parent.parent.parent.path;
  final icones = File(
    '$flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (icones.existsSync()) {
    final loader = FontLoader('MaterialIcons')
      ..addFont(Future.value(ByteData.sublistView(icones.readAsBytesSync())));
    await loader.load();
  }
}

Future<ByteData> _ler(String caminho) async =>
    ByteData.sublistView(File(caminho).readAsBytesSync());
