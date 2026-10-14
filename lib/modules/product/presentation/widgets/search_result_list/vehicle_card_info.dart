import 'package:app_jspecas/modules/vehicle/domain/entities/vehicle.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:jslabs_theme/themes/theme.dart';

class VehicleCardInfo extends StatelessWidget {
  final Vehicle vehicle;

  const VehicleCardInfo({
    super.key,
    required this.vehicle,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: !MaterialTheme.isCompactScreen(context)
          ? const BoxConstraints(
              maxWidth: 1400,
            )
          : const BoxConstraints(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'Marca: ',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontWeight: FontWeight.w500,
                      ),
                ),
                TextSpan(
                  text: vehicle.brand ?? 'Não informado',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),
              ],
            ),
          ),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'Fabricação: ',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontWeight: FontWeight.w500,
                      ),
                ),
                TextSpan(
                  text: vehicle.madeYear?.toString() ?? 'Não informado',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),
              ],
            ),
          ),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'Ano: ',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontWeight: FontWeight.w500,
                      ),
                ),
                TextSpan(
                  text: vehicle.modelYear?.toString() ?? 'Não informado',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),
              ],
            ),
          ),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'Chassi: ',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontWeight: FontWeight.w500,
                      ),
                ),
                TextSpan(
                  text: vehicle.chassis?.toString() ?? 'Não informado',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),
              ],
            ),
          ),
          if (vehicle.models.isNotEmpty) ...[
            ...vehicle.models.mapIndexed(
              (index, model) {
                return ExpansionTile(
                  initiallyExpanded: index == 0,
                  tilePadding: const EdgeInsets.all(0),
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero,
                  ),
                  childrenPadding: const EdgeInsets.all(0),
                  collapsedIconColor: Theme.of(context).colorScheme.primary,
                  dense: true,
                  title: RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: 'Modelo: ',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                        TextSpan(
                          text: model.name,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                        ),
                      ],
                    ),
                  ),
                  children: model.engines.map(
                    (engine) {
                      return SizedBox(
                        width: double.infinity,
                        child: Text(
                          'Motor: $engine',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                      );
                    },
                  ).toList(),
                );
              },
            ).toList(),
          ],
        ],
      ),
    );
  }
}
