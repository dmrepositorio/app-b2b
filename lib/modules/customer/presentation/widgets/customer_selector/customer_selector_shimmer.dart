// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:gap/gap.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/base_shimmer.dart';

class CustomerSelectorShimmer extends StatelessWidget {
  final int itemCount;

  const CustomerSelectorShimmer({
    super.key,
    this.itemCount = 1,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      itemBuilder: (context, index) => Container(
        padding: const EdgeInsets.all(16),
        child: const Row(
          children: [
            BaseShimmer(
              height: 30,
              width: 30,
              borderRadius: 25,
            ),
            Gap(12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BaseShimmer(
                    height: 15,
                  ),
                  Gap(6),
                  BaseShimmer(
                    height: 10,
                    width: 100,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      separatorBuilder: (context, index) => const Gap(8),
      itemCount: itemCount,
    );
  }
}
