import 'package:flutter/material.dart';

import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';

/// Popup cadastrado no painel (Banners → "Popup ao abrir o app"),
/// 1080 × 1350 px. Abre uma vez a cada vez que o app é aberto; a agenda de
/// entrar/sair do ar é filtrada pela API. Só fecha no "Continuar".
class PopupApp {
  static bool _jaAbriu = false;

  static Future<void> abrirSeHouver(BuildContext context) async {
    if (_jaAbriu) return;
    _jaAbriu = true;

    String? url;
    String? titulo;
    try {
      final r = await getIt<RestClient>().get(
        '/banners',
        queryParameters: {'slot': 'popup_app'},
      );
      final mapa = r as Map;
      final dados = mapa['data'] is Map ? mapa['data'] as Map : mapa;
      final lista = dados['banners'] as List? ?? const [];
      if (lista.isEmpty) return;
      final banner = lista.first as Map;
      url = banner['url']?.toString();
      titulo = banner['titulo']?.toString();
    } catch (_) {
      return; // sem rede ou sem popup: segue o app
    }
    if (url == null || !context.mounted) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PopScope(
        canPop: false,
        child: _PopupDialog(url: url!, titulo: titulo),
      ),
    );
  }
}

class _PopupDialog extends StatelessWidget {
  final String url;
  final String? titulo;

  const _PopupDialog({required this.url, this.titulo});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(20),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: AspectRatio(
              aspectRatio: 1080 / 1350,
              child: Image.network(
                url,
                fit: BoxFit.cover,
                semanticLabel: titulo,
                loadingBuilder: (_, child, progresso) => progresso == null
                    ? child
                    : const Center(
                        child: CircularProgressIndicator(color: SoColor.primary),
                      ),
                errorBuilder: (_, __, ___) => const Center(
                  child: Icon(Icons.image_not_supported_outlined, size: 40),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: SoButton(
              label: 'Continuar',
              height: 48,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    );
  }
}
