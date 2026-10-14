// Flutter imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/core/routes/app_router.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/base_card.dart';

class ProductDetailsLastPrice extends StatelessWidget {
  final String? orderId;
  final String? dateOfPurchase;
  final String? clientName;
  final String? productName;
  final String? unitPrice;
  final String? quantity;

  const ProductDetailsLastPrice({
    super.key,
    required this.orderId,
    required this.dateOfPurchase,
    required this.clientName,
    required this.productName,
    required this.unitPrice,
    required this.quantity,
  });

  @override
  Widget build(BuildContext context) {
    return BaseCard(
      padding: const EdgeInsets.symmetric(
        vertical: 22,
        horizontal: 16,
      ),
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SelectableText(
                'Cotação última compra',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              if (!MaterialTheme.isCompactScreen(context))
                SelectableText(
                  dateOfPurchase ?? 'Não disponível',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest,
                      ),
                ),
            ],
          ),
          if (MaterialTheme.isCompactScreen(context))
            SelectableText(
              dateOfPurchase ?? 'Não disponível',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color:
                        Theme.of(context).colorScheme.surfaceContainerHighest,
                  ),
            ),
          const Gap(12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Flexible(
                flex: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: () {
                          if (orderId != null) {
                            _redirectToOrder(orderId!);
                          }
                        },
                        child: RichText(
                          text: TextSpan(
                            text: 'Pedido: ',
                            style: Theme.of(context).textTheme.bodySmall,
                            children: [
                              TextSpan(
                                text: orderId ?? 'Não disponível',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color:
                                          Theme.of(context).colorScheme.primary,
                                      decoration: TextDecoration.underline,
                                      decorationColor:
                                          Theme.of(context).colorScheme.primary,
                                    ),
                              )
                            ],
                          ),
                        ),
                      ),
                    ),
                    const Gap(12),
                    SelectableText.rich(
                      textScaler: const TextScaler.linear(1.0),
                      style: Theme.of(context).textTheme.bodySmall,
                      TextSpan(
                        text: 'Parceiro: ',
                        style: Theme.of(context).textTheme.bodySmall,
                        children: [
                          TextSpan(
                            text: clientName,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(overflow: TextOverflow.ellipsis),
                          )
                        ],
                      ),
                    )
                  ],
                ),
              ),
              Flexible(
                flex: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    SelectableText(
                      textScaler: const TextScaler.linear(1.0),
                      'Valor',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                    ),
                    const Gap(4),
                    SelectableText(
                      unitPrice ?? 'Não disponível',
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(
                            fontWeight: FontWeight.w600,
                          )
                          .copyWith(
                            color: MaterialTheme.lime500.value,
                            fontSize: 30,
                          ),
                    )
                  ],
                ),
              )
            ],
          ),
          const Gap(22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                flex: 2,
                child: SelectableText(
                  textScaler: const TextScaler.linear(1.0),
                  'Produto: $productName',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              Flexible(
                flex: 1,
                child: SelectableText(
                  textScaler: const TextScaler.linear(1.0),
                  'Quantidade: $quantity',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              )
            ],
          )
        ],
      ),
    );
  }

  void _redirectToOrder(String orderId) async {
    final router = getIt<GoRouter>();
    router.pushRoute(
      AppRoutes.orderWallet,
      pathParameters: {
        'id': orderId,
      },
    );
  }
}
