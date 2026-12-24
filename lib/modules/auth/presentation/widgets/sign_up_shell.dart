// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:gap/gap.dart';
import 'package:jslabs_theme/themes/theme.dart';

// Project imports:
import 'package:app_jspecas/core/ui/social_ui.dart';

/// Moldura das telas de criar conta (dados da empresa e senha), no mesmo
/// padrão do login: topo escuro com brilho laranja e a marca, e o formulário
/// num card branco. No celular o card sobe da base como no login; em tela
/// larga ele fica centralizado com os cantos todos arredondados.
class SignUpShell extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onBack;
  final Widget child;

  const SignUpShell({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onBack,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final wide = MaterialTheme.getScreenSize(context) != ScreenSize.compact;

    return Theme(
      data: soDarkLoginTheme(),
      child: Scaffold(
        backgroundColor: SoColor.loginBg,
        resizeToAvoidBottomInset: true,
        body: GestureDetector(
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          behavior: HitTestBehavior.translucent,
          child: Stack(
            children: [
              // Brilho laranja no canto superior direito do topo escuro.
              Positioned(
                right: -140,
                top: -60,
                width: 380,
                height: 380,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        SoColor.primary.withValues(alpha: .3),
                        SoColor.primary.withValues(alpha: 0),
                      ],
                      stops: const [0, .7],
                    ),
                  ),
                ),
              ),
              if (wide) _wide(context) else _compact(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _compact(BuildContext context) {
    return CustomScrollView(
      // O formulário de cadastro tem rolagem própria; o primário fica com
      // ele para não haver dois donos do mesmo controlador.
      primary: false,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverToBoxAdapter(child: _Hero(onBack: onBack)),
        SliverToBoxAdapter(
          child: Container(
            margin: const EdgeInsets.only(top: 24),
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
            decoration: const BoxDecoration(
              color: SoColor.card,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(SoRadius.sheet),
              ),
            ),
            child: _content(),
          ),
        ),
        // O branco do card vai até o fim da tela, como no login.
        SliverFillRemaining(
          hasScrollBody: false,
          child: ColoredBox(
            color: SoColor.card,
            child: SizedBox(height: 16 + MediaQuery.paddingOf(context).bottom),
          ),
        ),
      ],
    );
  }

  Widget _wide(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        primary: false,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Hero(onBack: onBack),
              const Gap(24),
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: SoColor.card,
                  borderRadius: BorderRadius.circular(SoRadius.sheet),
                ),
                child: _content(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _content() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            letterSpacing: -.3,
            color: SoColor.ink,
            height: 1.2,
          ),
        ),
        const Gap(4),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 14, color: SoColor.muted),
        ),
        const Gap(20),
        child,
      ],
    );
  }
}

/// Topo escuro: voltar e a marca da Social.
class _Hero extends StatelessWidget {
  final VoidCallback onBack;

  const _Hero({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 24, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconButton(
              tooltip: 'Voltar',
              onPressed: onBack,
              icon: const Icon(
                Icons.arrow_back_rounded,
                color: SoColor.onPrimary,
              ),
            ),
            const Gap(8),
            Padding(
              padding: const EdgeInsets.only(left: 16),
              child: soSocialMark(height: 64),
            ),
          ],
        ),
      ),
    );
  }
}
