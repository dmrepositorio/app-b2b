// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/base_shimmer.dart';

enum ProductCardShimmerType {
  horizontal,
  vertical,
}

class ProductCardShimmer extends StatelessWidget {
  final ProductCardShimmerType type;
  final bool? forceWidth;

  const ProductCardShimmer({
    super.key,
    required this.type,
    this.forceWidth,
  });

  @override
  Widget build(BuildContext context) {
    return type == ProductCardShimmerType.horizontal
        ? Container(
            height: 132,
            width: (forceWidth ?? false) ? 240 : double.infinity,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceDim,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
            child: const Row(
              children: [
                SizedBox(width: 16),
                BaseShimmer(
                  height: 100,
                  width: 100,
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      BaseShimmer(height: 16),
                      SizedBox(height: 8),
                      BaseShimmer(
                        height: 16,
                        width: 160,
                      ),
                      SizedBox(height: 8),
                      BaseShimmer(
                        height: 16,
                        width: 80,
                      )
                    ],
                  ),
                ),
                SizedBox(width: 16),
              ],
            ),
          )
        : Container(
            height: 290,
            width: 210,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceDim,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 16),
                BaseShimmer(
                  height: 150,
                  // width: 150,
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(height: 8),
                      BaseShimmer(
                        height: 14,
                        width: 200,
                      ),
                      SizedBox(height: 8),
                      BaseShimmer(
                        height: 14,
                        width: 160,
                      ),
                      SizedBox(height: 8),
                      BaseShimmer(
                        height: 14,
                        width: 80,
                      )
                    ],
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      BaseShimmer(
                        height: 14,
                        width: 80,
                      )
                    ],
                  ),
                ),
              ],
            ),
          );
  }
}
