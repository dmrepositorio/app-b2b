// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/base_shimmer.dart';

class OrderWalletUserShimmer extends StatelessWidget {
  const OrderWalletUserShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        BaseShimmer(
          height: 60,
        ),
        SizedBox(
          height: 16,
        ),
        BaseShimmer(
          height: 60,
        ),
        SizedBox(
          height: 16,
        ),
        BaseShimmer(
          height: 60,
        ),
        SizedBox(
          height: 16,
        ),
        BaseShimmer(
          height: 60,
        )
      ],
    );
  }
}
