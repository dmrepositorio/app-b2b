// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:gap/gap.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/base_card.dart';
import 'package:jslabs_theme/widgets/primitives/base_shimmer.dart';

class ProductDetailsDesktopStockAvailabilityShimmer extends StatelessWidget {
  const ProductDetailsDesktopStockAvailabilityShimmer({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BaseShimmer(
          height: 16,
          width: 210,
        ),
        const Gap(16),
        const Row(
          children: [
            BaseShimmer(
              height: 16,
              width: 140,
            ),
            Gap(16),
            BaseShimmer(
              height: 16,
              width: 140,
            ),
          ],
        ),
        const Gap(16),
        BaseCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ...List.generate(
                10,
                (index) => Column(
                  children: [
                    Row(
                      children: [
                        ...List.generate(
                          7,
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
                    index != 9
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
