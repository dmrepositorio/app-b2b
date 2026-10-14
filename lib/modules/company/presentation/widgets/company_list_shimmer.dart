// Flutter imports:
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

// Package imports:
import 'package:gap/gap.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/base_shimmer.dart';

class CompanyListShimmer extends StatelessWidget {
  const CompanyListShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 300,
      child: ListView.separated(
        itemCount: 5,
        padding: const EdgeInsets.all(16),
        itemBuilder: (context, index) {
          return const Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Flexible(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    BaseShimmer(
                      height: 15,
                    ),
                    Gap(8),
                    BaseShimmer(
                      height: 15,
                      width: 200,
                    ),
                  ],
                ),
              ),
              Gap(16),
              BaseShimmer(
                height: 20,
                width: 20,
              ),
            ],
          );
        },
        separatorBuilder: (context, index) => const Gap(20),
      ),
    );
  }
}
