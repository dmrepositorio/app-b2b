// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:gap/gap.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';

// Project imports:
import 'package:jslabs_theme/themes/theme.dart';

/// Layout compartilhado do fluxo de vendas (placa → peças → pedido) no shell Gilliard.
class SellerFlowScaffold extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<SoHeaderAction> headerActions;
  final Widget body;
  final Widget? bottomBar;
  final SoPageKind kind;

  const SellerFlowScaffold({
    super.key,
    required this.title,
    required this.body,
    this.subtitle,
    this.headerActions = const [],
    this.bottomBar,
    this.kind = SoPageKind.interact,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      behavior: HitTestBehavior.translucent,
      child: Scaffold(
        backgroundColor: MaterialTheme.pageBg,
        appBar: SoHeader(
          title: title,
          kind: kind,
          showBack: true,
          actions: headerActions,
        ),
        bottomNavigationBar: bottomBar,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (subtitle != null) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
                child: Text(
                  subtitle!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: MaterialTheme.neutral600,
                  ),
                ),
              ),
              const Gap(4),
            ],
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

/// Card branco com sombra suave — mesmo padrão de Pedidos e Clientes.
class SellerFlowCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;

  const SellerFlowCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(20);

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.white,
        borderRadius: radius,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class SellerFlowBottomBar extends StatelessWidget {
  final Widget child;

  const SellerFlowBottomBar({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: child,
      ),
    );
  }
}

ButtonStyle sellerPrimaryButtonStyle() => FilledButton.styleFrom(
      backgroundColor: MaterialTheme.brandOrange,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );

ButtonStyle sellerSecondaryButtonStyle() => OutlinedButton.styleFrom(
      foregroundColor: MaterialTheme.ink,
      side: BorderSide(color: MaterialTheme.neutral400.withOpacity(0.6)),
      padding: const EdgeInsets.symmetric(vertical: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );

class SellerFlowSearchField extends StatelessWidget {
  final TextEditingController? controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;

  const SellerFlowSearchField({
    super.key,
    this.controller,
    required this.hintText,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        autofocus: autofocus,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(color: MaterialTheme.neutral400),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: MaterialTheme.neutral600,
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }
}

class SellerFlowInfoBanner extends StatelessWidget {
  final String message;
  final IconData icon;

  const SellerFlowInfoBanner({
    super.key,
    required this.message,
    this.icon = Icons.offline_bolt_outlined,
  });

  @override
  Widget build(BuildContext context) {
    return SellerFlowCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: MaterialTheme.brandOrange),
          const Gap(10),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: MaterialTheme.ink,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class SellerFlowSection extends StatelessWidget {
  final String title;
  final Widget child;

  const SellerFlowSection({
    super.key,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: MaterialTheme.ink,
                  ),
            ),
          ),
          SellerFlowCard(child: child),
        ],
      ),
    );
  }
}

/// Barra de progresso da carga do catálogo — etapa + contador sem estourar a linha.
class SellerFlowSyncProgressBar extends StatelessWidget {
  final String etapa;
  final int feitos;
  final int? total;
  final double? fracao;
  final EdgeInsetsGeometry padding;

  const SellerFlowSyncProgressBar({
    super.key,
    required this.etapa,
    required this.feitos,
    this.total,
    this.fracao,
    this.padding = const EdgeInsets.fromLTRB(20, 8, 20, 0),
  });

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall;
    final contador = total == null ? '$feitos' : '$feitos / $total';

    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  etapa,
                  style: style,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Gap(8),
              Flexible(
                child: Text(
                  contador,
                  style: style,
                  maxLines: 1,
                  textAlign: TextAlign.end,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const Gap(6),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              minHeight: 4,
              value: fracao,
            ),
          ),
        ],
      ),
    );
  }
}

class SellerFlowMenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Color? iconColor;
  final bool showDivider;

  const SellerFlowMenuTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.iconColor,
    this.showDivider = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: MaterialTheme.brandOrangeTint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      icon,
                      size: 20,
                      color: iconColor ?? MaterialTheme.brandOrange,
                    ),
                  ),
                  const Gap(12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: MaterialTheme.ink,
                          ),
                        ),
                        if (subtitle != null) ...[
                          const Gap(2),
                          Text(
                            subtitle!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: MaterialTheme.neutral600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: MaterialTheme.neutral400,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (showDivider)
          const Divider(height: 1, color: MaterialTheme.neutral200),
      ],
    );
  }
}

class SellerFlowSectionLabel extends StatelessWidget {
  final String title;

  const SellerFlowSectionLabel(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: MaterialTheme.neutral600,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

class SellerFlowEmptyState extends StatelessWidget {
  final String message;
  final IconData icon;

  const SellerFlowEmptyState({
    super.key,
    required this.message,
    this.icon = Icons.inventory_2_outlined,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: MaterialTheme.neutral400),
            const Gap(12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: MaterialTheme.neutral600),
            ),
          ],
        ),
      ),
    );
  }
}
