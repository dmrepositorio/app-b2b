// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:app_jspecas/modules/region/presentation/bloc/region_selector/region_selector_states.dart';

// Package imports:

class RegionIndicatorIcon extends StatelessWidget {
  final RegionSelectorState state;

  const RegionIndicatorIcon({
    super.key,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    if (state is RegionSelectorError) {
      return Icon(
        Icons.warning_amber_rounded,
        color: Theme.of(context).colorScheme.primary,
        size: 20,
      );
    } else if (state is RegionSelectorLoaded) {
      return Icon(
        Icons.expand_more_outlined,
        color: Theme.of(context).colorScheme.primary,
        size: 20,
      );
    } else {
      return SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(
          color: Theme.of(context).colorScheme.primary,
          strokeWidth: 2,
        ),
      );
    }
  }
}
