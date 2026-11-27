import 'package:flutter/material.dart';

import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';

/// Popup cadastrado no painel (Banners → "Popup ao abrir o app").
/// Abre uma vez a cada vez que o app é aberto; a agenda de entrar/sair do ar é
/// filtrada pela API. Exibe apenas a imagem (sem borda) com o X no topo.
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
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder: (_) => _PopupDialog(url: url!, titulo: titulo),
    );
  }
}

class _PopupDialog extends StatelessWidget {
  final String url;
  final String? titulo;

  const _PopupDialog({required this.url, this.titulo});

  @override
  Widget build(BuildContext context) {
    final tamanho = MediaQuery.sizeOf(context);

    return Dialog(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: tamanho.width - 32,
          maxHeight: tamanho.height * 0.85,
        ),
        child: Stack(
          children: [
            Image.network(
              url,
              fit: BoxFit.contain,
              semanticLabel: titulo,
              loadingBuilder: (_, child, progresso) => progresso == null
                  ? child
                  : const SizedBox(
                      width: 120,
                      height: 120,
                      child: Center(
                        child:
                            CircularProgressIndicator(color: SoColor.primary),
                      ),
                    ),
              errorBuilder: (_, __, ___) => const SizedBox(
                width: 120,
                height: 120,
                child: Center(
                  child: Icon(
                    Icons.image_not_supported_outlined,
                    size: 40,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: Material(
                color: Colors.black.withValues(alpha: 0.7),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.of(context).pop(),
                  child: const SizedBox(
                    width: 36,
                    height: 36,
                    child: Icon(
                      Icons.close_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
