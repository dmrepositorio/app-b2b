import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:app_jspecas/core/config/dio/dio_configs.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';

/// Atualização obrigatória, configurada no painel (Configurações → App).
///
/// Se a versão instalada está abaixo da mínima e "Forçar atualização" está
/// ligado, cobre o app inteiro com o aviso e o botão da loja. Pergunta ao abrir
/// e ao voltar do segundo plano: quem atualizou pela loja volta e o aviso some.
/// Falha na consulta não bloqueia: sem resposta, o app segue.
class AtualizacaoGate extends StatefulWidget {
  const AtualizacaoGate({super.key, required this.child});

  final Widget child;

  @override
  State<AtualizacaoGate> createState() => _AtualizacaoGateState();
}

class _AtualizacaoGateState extends State<AtualizacaoGate>
    with WidgetsBindingObserver {
  bool _obrigatoria = false;
  String? _mensagem;
  String? _loja;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _consultar();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState estado) {
    if (estado == AppLifecycleState.resumed) _consultar();
  }

  Future<void> _consultar() async {
    try {
      final instalada = (await PackageInfo.fromPlatform()).version;
      final r = await Dio(DioOptions().baseOptions).get<String>(
        '/settings/app-versao/verificar',
        queryParameters: {'versao': instalada},
      );
      final dados = (jsonDecode(r.data ?? '{}') as Map)['data'] as Map?;
      if (!mounted || dados == null) return;
      setState(() {
        _obrigatoria = dados['forcar_atualizacao'] == true;
        _mensagem = dados['mensagem'] as String?;
        _loja = dados['loja_url'] as String?;
      });
    } catch (_) {
      // Sem resposta, mantém o que estava.
    }
  }

  /// Só abre a Google Play: o link vem do banco, e um link trocado não pode
  /// levar a pessoa para um site qualquer com cara de atualização.
  Uri? get _destino {
    final uri = Uri.tryParse(_loja ?? '');
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.toLowerCase() != 'play.google.com') {
      return null;
    }
    return uri;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final destino = _destino;
    return Stack(
      children: [
        widget.child,
        if (_obrigatoria)
          Positioned.fill(
            child: Material(
              color: SoColor.dark,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 88,
                          height: 88,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: SoColor.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.system_update,
                              size: 40, color: SoColor.onPrimary),
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Atualize o aplicativo',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: soFontFamily,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _mensagem ??
                            'Uma nova versão do aplicativo está disponível. Por favor, atualize para continuar usando.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: soFontFamily,
                          fontSize: 14,
                          height: 1.5,
                          color: SoColor.neutral300,
                        ),
                      ),
                      if (destino != null) ...[
                        const SizedBox(height: 30),
                        SoButton(
                          label: 'Atualizar agora',
                          onPressed: () => launchUrl(destino,
                              mode: LaunchMode.externalApplication),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
