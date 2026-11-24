// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter/foundation.dart';

// Package imports:
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:universal_html/html.dart' as html;

// Project imports:
import 'package:app_jspecas/modules/sales/data/datasources/orcamento_datasource.dart';

/// Baixa o PDF do orçamento da API e abre imediatamente o menu nativo de
/// compartilhamento do celular para escolher o app (WhatsApp, e-mail, etc.).
Future<void> compartilharOrcamentoPdf({
  required OrcamentoDatasource api,
  required int id,
  String? clienteNome,
}) async {
  final bytes = await api.baixarPdfBytes(id);
  final nomeArquivo = 'orcamento_$id.pdf';

  if (kIsWeb) {
    _baixarWeb(bytes, nomeArquivo);
    return;
  }

  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/$nomeArquivo');
  await file.writeAsBytes(bytes, flush: true);

  final texto = clienteNome != null && clienteNome.trim().isNotEmpty
      ? 'Orçamento #$id - ${clienteNome.trim()}'
      : 'Orçamento #$id';

  await SharePlus.instance.share(
    ShareParams(
      files: [
        XFile(
          file.path,
          mimeType: 'application/pdf',
          name: nomeArquivo,
        ),
      ],
      subject: 'Orçamento #$id',
      text: texto,
    ),
  );
}

/// Baixa o PDF do orçamento e abre no visualizador padrão do aparelho.
Future<void> abrirOrcamentoPdf({
  required OrcamentoDatasource api,
  required int id,
}) async {
  final bytes = await api.baixarPdfBytes(id);
  final nomeArquivo = 'orcamento_$id.pdf';

  if (kIsWeb) {
    _baixarWeb(bytes, nomeArquivo);
    return;
  }

  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/$nomeArquivo');
  await file.writeAsBytes(bytes, flush: true);
  await OpenFilex.open(file.path);
}

void _baixarWeb(Uint8List bytes, String fileName) {
  final blob = html.Blob([bytes], 'application/pdf');
  final url = html.Url.createObjectUrlFromBlob(blob);
  html.AnchorElement(href: url)
    ..setAttribute('download', fileName)
    ..click();
  html.Url.revokeObjectUrl(url);
}
