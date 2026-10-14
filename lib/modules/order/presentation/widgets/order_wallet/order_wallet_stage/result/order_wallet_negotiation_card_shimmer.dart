// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:gap/gap.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/base_shimmer.dart';

class OrderWalletNegotiationCardShimmer extends StatelessWidget {
  final int itemCount;
  const OrderWalletNegotiationCardShimmer({
    super.key,
    required this.itemCount,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: itemCount,
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemBuilder: (context, index) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  BaseShimmer(height: 16, width: 16),
                  Gap(8),
                  BaseShimmer(height: 16, width: 80),
                ],
              ),
              Gap(16),
              BaseShimmer(
                height: 16,
                width: 96,
              ),
              Gap(8),
              BaseShimmer(
                height: 16,
                width: 96,
              ),
            ],
          ),
        );
      },
      separatorBuilder: (context, index) => const Gap(16),
    );
  }
}
