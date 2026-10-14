// Flutter imports:
import 'package:flutter/widgets.dart';

// Package imports:
import 'package:gap/gap.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/base_form_field_shimmer.dart';

class OrderHeaderModalShimmer extends StatelessWidget {
  const OrderHeaderModalShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        BaseFormFieldShimmer(),
        Gap(16),
        BaseFormFieldShimmer(),
        Gap(16),
        BaseFormFieldShimmer(),
        Gap(16),
        BaseFormFieldShimmer(),
      ],
    );
  }
}
