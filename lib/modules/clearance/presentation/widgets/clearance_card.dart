// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:gap/gap.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/base_card.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/clearance/domain/entities/clearance.dart';

class ClearanceCard extends StatelessWidget {
  final Clearance clearance;
  final bool simple;
  const ClearanceCard({
    super.key,
    required this.clearance,
    this.simple = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border(
          right: BorderSide(
            color: Theme.of(context).colorScheme.primary,
            width: 3,
          ),
        ),
      ),
      child: BaseCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SelectableText(
              clearance.eventDescription,
              style: simple
                  ? Theme.of(context).textTheme.bodySmall
                  : Theme.of(context).textTheme.bodyMedium,
            ),
            if (!simple) ...[
              const Gap(4),
              SelectableText(
                clearance.description ?? 'Sem descrição',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            SelectableText.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'Evento: ',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 14,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                  ),
                  TextSpan(
                    text: clearance.eventId.toString(),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: 14,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                  ),
                ],
              ),
            ),
            SelectableText.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'Data: ',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 14,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                  ),
                  TextSpan(
                    text: Helpers.dateTimeToString(
                      clearance.requestDate,
                      withTime: true,
                    ),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: 14,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
