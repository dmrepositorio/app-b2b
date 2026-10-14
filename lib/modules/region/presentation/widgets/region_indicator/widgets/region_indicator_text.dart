// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:app_jspecas/modules/region/presentation/bloc/region_selector/region_selector_states.dart';

class RegionIndicatorText extends StatelessWidget {
  final RegionSelectorState state;

  const RegionIndicatorText({
    super.key,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    if (state is RegionSelectorError) {
      return Text(
        'Erro ao carregar regiões',
        style: Theme.of(context).textTheme.bodySmall,
      );
    } else if (state is RegionSelectorLoaded) {
      return Text(
        (state as RegionSelectorLoaded).selectedRegion!.name!,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontSize: MediaQuery.textScalerOf(context).scale(16),
            ),
      );
    } else {
      return Text(
        'Carregando regiões...',
        style: Theme.of(context).textTheme.bodySmall,
      );
    }
  }
}
