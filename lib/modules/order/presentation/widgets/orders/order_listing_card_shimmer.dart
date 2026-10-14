// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:gap/gap.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/base_card.dart';
import 'package:jslabs_theme/widgets/primitives/base_shimmer.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/core/utils/helpers.dart';

class OrderListingCardShimmer extends StatelessWidget {
  final int itemCount;
  final ScrollController? scrollController;

  const OrderListingCardShimmer({
    super.key,
    this.itemCount = 5,
    this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    if (MaterialTheme.getScreenSize(context) != ScreenSize.compact) {
      return GridView.builder(
        itemCount: itemCount,
        shrinkWrap: true,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: Helpers.getGridCrossAxisCount(
            context,
            minCount: 3,
          ),
          mainAxisExtent: 190,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
        ),
        itemBuilder: (context, index) {
          return const BaseCard(
            padding: EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 18,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    BaseShimmer(
                      height: 14,
                      width: 140,
                    ),
                    Spacer(),
                    BaseShimmer(
                      height: 14,
                      width: 70,
                    ),
                  ],
                ),
                Gap(18),
                BaseShimmer(
                  height: 14,
                  width: 200,
                ),
                Gap(18),
                BaseShimmer(
                  height: 14,
                  width: 100,
                ),
              ],
            ),
          );
        },
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      itemCount: itemCount,
      controller: scrollController,
      itemBuilder: (context, index) {
        return const BaseCard(
          padding: EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 18,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  BaseShimmer(
                    height: 14,
                    width: 140,
                  ),
                  Spacer(),
                  BaseShimmer(
                    height: 14,
                    width: 70,
                  ),
                ],
              ),
              Gap(18),
              BaseShimmer(
                height: 14,
                width: 200,
              ),
              Gap(18),
              BaseShimmer(
                height: 14,
                width: 100,
              ),
            ],
          ),
        );
      },
      separatorBuilder: (context, index) => const Gap(8),
    );
  }
}
