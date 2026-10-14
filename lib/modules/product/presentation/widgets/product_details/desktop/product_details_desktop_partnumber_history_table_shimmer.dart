// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:gap/gap.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/base_card.dart';
import 'package:jslabs_theme/widgets/primitives/base_shimmer.dart';

class ProductDetailsDesktopPartNumberHistoryTableShimmer
    extends StatelessWidget {
  const ProductDetailsDesktopPartNumberHistoryTableShimmer({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Gap(12),
        const BaseShimmer(
          height: 16,
          width: 280,
        ),
        const Gap(16),
        BaseCard(
          width: 430,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ...List.generate(
                6,
                (index) => Column(
                  children: [
                    Row(
                      children: [
                        ...List.generate(
                          2,
                          (index) => const Expanded(
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              child: BaseShimmer(
                                height: 16,
                              ),
                            ),
                          ),
                        ).toList(),
                      ],
                    ),
                    index != 5
                        ? Column(
                            children: [
                              const Gap(16),
                              Divider(
                                color: Theme.of(context).colorScheme.outline,
                              ),
                              const Gap(16),
                            ],
                          )
                        : const SizedBox.shrink(),
                  ],
                ),
              ).toList(),
            ],
          ),
        ),
      ],
    );
  }
}
