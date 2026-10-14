// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/base_shimmer.dart';

class HomeCategoryListShimmer extends StatelessWidget {
  final int itemCount;

  const HomeCategoryListShimmer({
    super.key,
    required this.itemCount,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 110,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: itemCount,
        shrinkWrap: true,
        itemBuilder: (context, index) {
          return Container(
            height: 110,
            width: 100,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceDim,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
            child: const Column(
              children: [
                BaseShimmer(
                  height: 50,
                  // width: 80,
                ),
                Spacer(),
                BaseShimmer(
                  height: 16,
                  width: 80,
                ),
              ],
            ),
          );
        },
        separatorBuilder: (context, index) {
          return const SizedBox(width: 28);
        },
      ),
    );
  }
}
