import 'package:app_jspecas/modules/company/presentation/widgets/company_indicator.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/presentation/widgets/negotiation_indicator.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:jslabs_theme/widgets/responsive/responsive_builder.dart';

class ConfigsIndicator extends StatefulWidget {
  const ConfigsIndicator({super.key});

  @override
  State<ConfigsIndicator> createState() => _ConfigsIndicatorState();
}

class _ConfigsIndicatorState extends State<ConfigsIndicator> {
  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      mobileChild: SizedBox(
        width: double.infinity,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CompanyIndicator(
                isCompact: true,
              ),
              const Padding(
                padding: EdgeInsets.only(left: 8),
                child: NegotiationIndicator(),
              ),
            ],
          ),
        ),
      ),
      desktopChild: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CompanyIndicator(
            isCompact: true,
          ),
          const Gap(8),
          const NegotiationIndicator(),
        ],
      ),
    );
  }
}
