import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:app_jspecas/core/config/marca.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';

/// Splash do design: marca no fundo escuro com o brilho laranja, barra de
/// progresso e a frase da Social. Por cima do app — o router continua
/// montado embaixo, então o login já está pronto quando ela some.
///
/// Antes era um vídeo (assets/videos/social-splash.mp4) que nunca chegou ao
/// repositório: sem ele o app nem empacotava.
class AppSplashGate extends StatefulWidget {
  const AppSplashGate({super.key, required this.child, this.mostrar});

  final Widget child;

  /// Força mostrar (ou não) o splash; nulo = mostra, menos em teste e web.
  @visibleForTesting
  final bool? mostrar;

  @override
  State<AppSplashGate> createState() => _AppSplashGateState();
}

class _AppSplashGateState extends State<AppSplashGate>
    with SingleTickerProviderStateMixin {
  // Em teste o splash só atrasaria cada pump.
  late bool _show = widget.mostrar ??
      !(kIsWeb || Platform.environment.containsKey('FLUTTER_TEST'));

  late final _progresso = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    if (!_show) return;
    _progresso.forward().whenComplete(() {
      if (mounted) setState(() => _show = false);
    });
  }

  @override
  void dispose() {
    _progresso.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Fica acima do MaterialApp (ver AppBoot), então não herda Directionality.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        children: [
          widget.child,
          Positioned.fill(
            child: IgnorePointer(
              ignoring: !_show,
              child: AnimatedOpacity(
                opacity: _show ? 1 : 0,
                duration: const Duration(milliseconds: 300),
                child: _Splash(progresso: _progresso),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Splash extends StatelessWidget {
  final Animation<double> progresso;

  const _Splash({required this.progresso});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: SoColor.dark,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Brilho laranja que sai da direita, como no design.
          Positioned(
            right: -120,
            top: 120,
            child: SizedBox(
              width: 420,
              height: 420,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      SoColor.primary.withValues(alpha: .28),
                      SoColor.primary.withValues(alpha: 0),
                    ],
                    stops: const [0, .7],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      soSocialMark(height: 112),
                      const SizedBox(height: 22),
                      const Text(
                        'FORÇA DE VENDAS',
                        style: TextStyle(
                          fontFamily: soFontFamily,
                          fontSize: 12,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w600,
                          color: SoColor.neutral400,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(40, 0, 40, 40),
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(SoRadius.pill),
                        child: SizedBox(
                          width: 120,
                          height: 3,
                          child: AnimatedBuilder(
                            animation: progresso,
                            builder: (_, __) => LinearProgressIndicator(
                              value: progresso.value,
                              backgroundColor: const Color(0x1FFFFFFF),
                              color: SoColor.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        Marca.frase,
                        style: TextStyle(
                          fontFamily: soFontFamily,
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: SoColor.muted,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
