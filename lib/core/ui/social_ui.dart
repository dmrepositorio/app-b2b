/// Kit visual do app no padrão do design "Social App Redesign" (o mesmo do
/// site B2B): topo escuro, laranja, cards brancos com borda, botões pill.
///
/// Substitui o pacote so_ui, que vivia só na máquina de quem o criou e
/// impedia o app de compilar em qualquer outro lugar. Os nomes (`SoButton`,
/// `SoCard`…) ficaram iguais para as telas não mudarem de API.
library;

import 'package:app_jspecas/core/config/marca.dart';
import 'package:flutter/material.dart';
import 'package:jslabs_theme/jslabs_theme.dart';

export 'package:jslabs_theme/jslabs_theme.dart' show SoColor, SoRadius;

/// Fonte do design, embutida em assets/fonts.
const soFontFamily = 'InstrumentSans';

/// `home` e `interact` têm topo escuro (telas de aba); `sub` é a tela
/// empilhada, de topo branco com voltar.
enum SoPageKind { home, sub, interact }

enum SoButtonVariant { primary, secondary, outline, ghost }

// ---------------------------------------------------------------- temas

ThemeData soLightTheme() {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: soFontFamily,
    colorScheme: ColorScheme.fromSeed(
      seedColor: SoColor.primary,
      primary: SoColor.primary,
      onPrimary: SoColor.onPrimary,
      surface: SoColor.card,
      onSurface: SoColor.ink,
      error: SoColor.danger,
    ),
    scaffoldBackgroundColor: SoColor.background,
  );
  return base.copyWith(
    dividerColor: SoColor.border,
    inputDecorationTheme: _inputTheme(),
    textTheme: base.textTheme.apply(
      bodyColor: SoColor.ink,
      displayColor: SoColor.ink,
    ),
  );
}

/// Login: mesmo tema, só que a página nasce sobre o fundo escuro.
ThemeData soDarkLoginTheme() =>
    soLightTheme().copyWith(scaffoldBackgroundColor: SoColor.loginBg);

InputDecorationTheme _inputTheme() {
  OutlineInputBorder borda(Color cor, [double largura = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(SoRadius.sm),
        borderSide: BorderSide(color: cor, width: largura),
      );

  return InputDecorationTheme(
    filled: true,
    fillColor: SoColor.card,
    isDense: false,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    hintStyle: const TextStyle(color: SoColor.neutral400, fontSize: 14),
    labelStyle: const TextStyle(color: SoColor.ink, fontSize: 14),
    floatingLabelStyle: const TextStyle(
      color: SoColor.ink,
      fontSize: 13,
      fontWeight: FontWeight.w600,
    ),
    border: borda(SoColor.border),
    enabledBorder: borda(SoColor.border),
    focusedBorder: borda(SoColor.primary, 1.5),
    errorBorder: borda(SoColor.danger),
    focusedErrorBorder: borda(SoColor.danger, 1.5),
  );
}

/// Campo do formulário: rótulo acima da borda, como os `<label>` do design.
InputDecoration soInputDecoration({String? label, String? hint}) =>
    InputDecoration(
      labelText: label,
      hintText: hint,
      floatingLabelBehavior: FloatingLabelBehavior.always,
    );

/// Campo do login, sobre o card branco do formulário.
InputDecoration soLoginInputDecoration({String? hint}) =>
    InputDecoration(hintText: hint);

// ---------------------------------------------------------------- marca

/// Marca da empresa (`Marca.imagem`). O da Social é o logo oficial (selo branco com "SOCIAL" em estêncil,
/// "DISTRIBUIDORA" e "Peças & Acessórios"), recortado de
/// assets/images/primary_logo.png. Imagem e não texto: a letra do logo não
/// existe como fonte.
Widget soSocialMark({double height = 90}) => Image.asset(
      Marca.imagem,
      height: height,
      fit: BoxFit.contain,
      semanticLabel: Marca.nomeCompleto,
    );

// ---------------------------------------------------------------- botões

/// Botão pill do design. `pill: false` só arredonda menos, para caber em
/// linha de formulário.
class SoButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final SoButtonVariant variant;
  final bool pill;
  final IconData? icon;
  final double height;

  const SoButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.variant = SoButtonVariant.primary,
    this.pill = true,
    this.icon,
    this.height = 52,
  });

  @override
  Widget build(BuildContext context) {
    final ativo = onPressed != null && !loading;
    final (fundo, texto, borda) = switch (variant) {
      SoButtonVariant.primary => (
          ativo ? SoColor.primary : SoColor.primarySoft,
          SoColor.onPrimary,
          null,
        ),
      SoButtonVariant.secondary => (
          SoColor.primaryTint,
          SoColor.primary,
          null,
        ),
      SoButtonVariant.outline => (
          Colors.transparent,
          ativo ? SoColor.ink : SoColor.neutral400,
          ativo ? SoColor.ink : SoColor.neutral300,
        ),
      SoButtonVariant.ghost => (
          Colors.transparent,
          SoColor.primary,
          null,
        ),
    };

    final raio = BorderRadius.circular(pill ? SoRadius.pill : SoRadius.sm);

    return SizedBox(
      height: height,
      child: Material(
        color: fundo,
        shape: RoundedRectangleBorder(
          borderRadius: raio,
          side: borda == null ? BorderSide.none : BorderSide(color: borda),
        ),
        child: InkWell(
          borderRadius: raio,
          onTap: ativo ? onPressed : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Center(
              child: loading
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: texto,
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (icon != null) ...[
                          Icon(icon, size: 20, color: texto),
                          const SizedBox(width: 8),
                        ],
                        Flexible(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: soFontFamily,
                              color: texto,
                              fontSize: 15,
                              fontWeight: variant == SoButtonVariant.primary
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Abas em pill (Todos / Ativos / PJ…): a escolhida fica escura.
class SoPills extends StatelessWidget {
  final List<String> tabs;
  final int activeIndex;
  final ValueChanged<int> onSelect;

  const SoPills({
    super.key,
    required this.tabs,
    required this.activeIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < tabs.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            SoPill(
              label: tabs[i],
              active: i == activeIndex,
              onTap: () => onSelect(i),
            ),
          ],
        ],
      ),
    );
  }
}

class SoPill extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback? onTap;

  const SoPill({
    super.key,
    required this.label,
    this.active = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? SoColor.ink : SoColor.card,
      shape: StadiumBorder(
        side: BorderSide(color: active ? SoColor.ink : SoColor.border),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: soFontFamily,
              fontSize: 13,
              fontWeight: active ? FontWeight.w600 : FontWeight.w500,
              color: active ? SoColor.onPrimary : SoColor.ink,
            ),
          ),
        ),
      ),
    );
  }
}

/// Selo pequeno de status ("Ativo", "PJ", "RASCUNHO").
class SoBadge extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;

  const SoBadge({
    super.key,
    required this.label,
    this.background = SoColor.background,
    this.foreground = SoColor.muted,
  });

  const SoBadge.accent({super.key, required this.label})
      : background = SoColor.primaryTint,
        foreground = SoColor.primary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(SoRadius.pill),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: soFontFamily,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: foreground,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- cards

/// Card branco com borda fina, raio 16 — a superfície padrão do design.
class SoCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  const SoCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final raio = BorderRadius.circular(SoRadius.md);

    return Material(
      color: SoColor.card,
      shape: RoundedRectangleBorder(
        borderRadius: raio,
        side: const BorderSide(color: SoColor.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Rótulo de seção dentro do card: "CLIENTE", "ITENS", "PAGAMENTO E FRETE".
class SoSectionLabel extends StatelessWidget {
  final String text;
  final Widget? trailing;

  const SoSectionLabel(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    final rotulo = Text(
      text.toUpperCase(),
      style: const TextStyle(
        fontFamily: soFontFamily,
        fontSize: 11,
        letterSpacing: 1.5,
        fontWeight: FontWeight.w600,
        color: SoColor.muted,
      ),
    );
    if (trailing == null) return rotulo;
    return Row(
      children: [
        Expanded(child: rotulo),
        const SizedBox(width: 8),
        trailing!,
      ],
    );
  }
}

/// Ícone em círculo laranja-claro, usado nas linhas de lista do design.
class SoIconBubble extends StatelessWidget {
  final IconData icon;
  final double size;

  const SoIconBubble(this.icon, {super.key, this.size = 36});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: SoColor.primaryTint,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: size * .55, color: SoColor.primary),
    );
  }
}

/// Aviso laranja-claro com ícone ("Salvo no aparelho…").
class SoNotice extends StatelessWidget {
  final IconData icon;
  final String text;

  const SoNotice({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: SoColor.primaryTint,
        borderRadius: BorderRadius.circular(SoRadius.sm),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: SoColor.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontFamily: soFontFamily,
                fontSize: 13,
                height: 1.45,
                color: SoColor.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- topo

class SoHeaderAction {
  final String id;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const SoHeaderAction({
    required this.id,
    required this.icon,
    required this.label,
    required this.onTap,
  });
}

/// Topo das telas. `home`/`interact`: fundo escuro, título branco grande e
/// ações em círculo vazado. `sub`: fundo branco, voltar e título 20px.
class SoHeader extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final SoPageKind kind;
  final bool showBack;
  final VoidCallback? onBack;
  final List<SoHeaderAction> actions;
  final double? height;

  /// Marca opcional à direita do título (aba Produtos).
  final Widget? mark;

  /// Conteúdo extra embaixo do título, dentro da faixa escura (busca).
  final Widget? bottom;

  const SoHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.kind = SoPageKind.sub,
    this.showBack = false,
    this.onBack,
    this.actions = const [],
    this.height,
    this.mark,
    this.bottom,
  });

  bool get _escuro => kind != SoPageKind.sub;

  /// Calculada pelo que o topo desenha: a linha (voltar de 48 ou título com
  /// subtítulo), o respiro 8 + 14, a borda do branco e o `bottom` (busca de
  /// 48). Altura fixa estourava quando havia voltar.
  @override
  Size get preferredSize {
    if (height != null) return Size.fromHeight(height!);
    // Alturas de linha fixas no texto (abaixo): a conta não depende da
    // fonte carregada — nos testes a InstrumentSans não carrega e o topo
    // estourava 3px.
    final titulo =
        (_escuro ? 22 * 1.3 : 20 * 1.3) + (subtitle != null ? 13 * 1.4 : 0);
    var linha = titulo;
    if (showBack && linha < 48) linha = 48;
    if (actions.isNotEmpty && linha < 40) linha = 40;
    return Size.fromHeight(
      linha + 22 + (_escuro ? 0 : 1) + (bottom != null ? 14 + 48 : 0),
    );
  }

  @override
  Widget build(BuildContext context) {
    final corTexto = _escuro ? SoColor.onPrimary : SoColor.ink;

    final linha = Row(
      children: [
        if (showBack) ...[
          IconButton(
            tooltip: 'Voltar',
            icon: Icon(Icons.arrow_back_rounded, color: corTexto),
            onPressed: onBack ?? () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(width: 2),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: soFontFamily,
                  color: corTexto,
                  fontSize: _escuro ? 22 : 20,
                  height: 1.3,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -.3,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: const TextStyle(
                    fontFamily: soFontFamily,
                    color: SoColor.neutral400,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
            ],
          ),
        ),
        if (mark != null) mark!,
        for (final a in actions) ...[
          const SizedBox(width: 8),
          _AcaoTopo(acao: a, escuro: _escuro),
        ],
      ],
    );

    return Material(
      color: _escuro ? SoColor.dark : SoColor.card,
      child: SafeArea(
        bottom: false,
        child: Container(
          decoration: _escuro
              ? null
              : const BoxDecoration(
                  border: Border(bottom: BorderSide(color: SoColor.border)),
                ),
          padding: EdgeInsets.fromLTRB(showBack ? 4 : 20, 8, 16, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              linha,
              if (bottom != null) ...[const SizedBox(height: 14), bottom!],
            ],
          ),
        ),
      ),
    );
  }
}

class _AcaoTopo extends StatelessWidget {
  final SoHeaderAction acao;
  final bool escuro;

  const _AcaoTopo({required this.acao, required this.escuro});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: acao.label,
      child: Material(
        color: Colors.transparent,
        shape: CircleBorder(
          side: BorderSide(
            color: escuro ? const Color(0x2EFFFFFF) : SoColor.border,
          ),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: acao.onTap,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(
              acao.icon,
              size: 20,
              color: escuro ? SoColor.onPrimary : SoColor.muted,
            ),
          ),
        ),
      ),
    );
  }
}

/// Campo de busca em pill branca com o botão laranja redondo, do topo escuro.
class SoSearchField extends StatelessWidget {
  final TextEditingController? controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onSearch;

  const SoSearchField({
    super.key,
    this.controller,
    required this.hint,
    this.onChanged,
    this.onSubmitted,
    this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.only(left: 18, right: 4),
      decoration: BoxDecoration(
        color: SoColor.card,
        borderRadius: BorderRadius.circular(SoRadius.pill),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              textInputAction: TextInputAction.search,
              style: const TextStyle(fontFamily: soFontFamily, fontSize: 14),
              decoration: InputDecoration(
                hintText: hint,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                isCollapsed: true,
              ),
            ),
          ),
          Material(
            color: SoColor.primary,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onSearch ??
                  (onSubmitted == null || controller == null
                      ? null
                      : () => onSubmitted!(controller!.text)),
              child: const SizedBox(
                width: 40,
                height: 40,
                child: Icon(Icons.search_rounded,
                    size: 20, color: SoColor.onPrimary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- rodapé

class SoFooterItem {
  final String id;
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const SoFooterItem({
    required this.id,
    required this.label,
    required this.icon,
    this.active = false,
    required this.onTap,
  });
}

/// Barra de abas inferior: a ativa ganha a pill laranja-clara atrás do ícone.
class SoFooter extends StatelessWidget {
  final List<SoFooterItem> items;
  final SoPageKind kind;

  const SoFooter({super.key, required this.items, this.kind = SoPageKind.home});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: SoColor.card,
        border: Border(top: BorderSide(color: SoColor.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
          child: Row(
            children: [
              for (final item in items) Expanded(child: _Aba(item: item)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Aba extends StatelessWidget {
  final SoFooterItem item;

  const _Aba({required this.item});

  @override
  Widget build(BuildContext context) {
    final cor = item.active ? SoColor.primary : SoColor.muted;

    return InkWell(
      borderRadius: BorderRadius.circular(SoRadius.sm),
      onTap: item.onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 44,
            height: 28,
            decoration: BoxDecoration(
              color: item.active ? SoColor.primaryTint : Colors.transparent,
              borderRadius: BorderRadius.circular(SoRadius.pill),
            ),
            child: Icon(item.icon, size: 22, color: cor),
          ),
          const SizedBox(height: 4),
          Text(
            item.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: soFontFamily,
              fontSize: 11,
              fontWeight: item.active ? FontWeight.w600 : FontWeight.w400,
              color: cor,
            ),
          ),
        ],
      ),
    );
  }
}

/// Botão redondo laranja flutuante (+ / adicionar cliente).
class SoFab extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final String tooltip;

  const SoFab({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: SoColor.primary.withValues(alpha: .4),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Material(
          color: SoColor.primary,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed,
            child: SizedBox(
              width: 56,
              height: 56,
              child: Icon(icon, size: 28, color: SoColor.onPrimary),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- gaveta

/// Gaveta que sobe de baixo: alça, título 20px e o X em círculo, como a
/// "Ações rápidas" do design.
Future<T?> showSoDrawer<T>({
  required BuildContext context,
  required String title,
  String? subtitle,
  required WidgetBuilder builder,
  double heightFactor = .85,
  Widget? footer,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: SoColor.card,
    barrierColor: SoColor.scrim,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(SoRadius.sheet)),
    ),
    builder: (ctx) {
      final teclado = MediaQuery.of(ctx).viewInsets.bottom;

      return Padding(
        padding: EdgeInsets.only(bottom: teclado),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * heightFactor,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: SoColor.border,
                      borderRadius: BorderRadius.circular(SoRadius.pill),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontFamily: soFontFamily,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -.3,
                              color: SoColor.ink,
                            ),
                          ),
                          if (subtitle != null)
                            Text(
                              subtitle,
                              style: const TextStyle(
                                fontFamily: soFontFamily,
                                fontSize: 13,
                                color: SoColor.muted,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Material(
                      color: SoColor.background,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => Navigator.of(ctx).pop(),
                        child: const SizedBox(
                          width: 32,
                          height: 32,
                          child: Icon(Icons.close_rounded,
                              size: 18, color: SoColor.muted),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Flexible(child: builder(ctx)),
                if (footer != null) ...[const SizedBox(height: 12), footer],
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// Linha de opção dentro da gaveta: ícone em bolha, título, subtítulo e seta.
class SoOptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const SoOptionTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SoCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          SoIconBubble(icon, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: soFontFamily,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: const TextStyle(
                      fontFamily: soFontFamily,
                      fontSize: 12,
                      color: SoColor.muted,
                    ),
                  ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded,
              size: 22, color: SoColor.neutral400),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- movimento

/// Entrada suave em cascata: cada bloco sobe um pouco depois do anterior.
class SoAppear extends StatelessWidget {
  final int index;
  final Widget child;

  const SoAppear({super.key, this.index = 0, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 260 + 60 * index),
      curve: Curves.easeOutCubic,
      builder: (_, t, filho) => Opacity(
        opacity: t,
        child:
            Transform.translate(offset: Offset(0, 12 * (1 - t)), child: filho),
      ),
      child: child,
    );
  }
}

/// Troca de conteúdo com fade (lista ↔ mensagem).
class SoSwitch extends StatelessWidget {
  final Widget child;

  const SoSwitch({super.key, required this.child});

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
      duration: const Duration(milliseconds: 200), child: child);
}
