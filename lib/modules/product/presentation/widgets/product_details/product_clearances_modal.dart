// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:gap/gap.dart';

// Project imports:
import 'package:app_jspecas/modules/clearance/domain/entities/clearance.dart';
import 'package:app_jspecas/modules/clearance/presentation/widgets/clearance_card.dart';

class ProductClearancesModal extends StatefulWidget {
  final List<Clearance> clearances;

  const ProductClearancesModal({
    super.key,
    required this.clearances,
  });

  @override
  State<ProductClearancesModal> createState() => _ProductClearancesModalState();

  static Future<void> show({
    required BuildContext context,
    required List<Clearance> clearances,
  }) {
    return showDialog(
      context: context,
      builder: (context) => ProductClearancesModal(clearances: clearances),
    );
  }
}

class _ProductClearancesModalState extends State<ProductClearancesModal> {
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        'Atenção!',
        style: Theme.of(context).textTheme.headlineMedium,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'O produto adicionado gerou as seguintes liberações:',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const Gap(8),
          if (widget.clearances.length == 1)
            ClearanceCard(
              clearance: widget.clearances.first,
            )
          else
            SizedBox(
              height: 150,
              width: double.maxFinite,
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: widget.clearances.length,
                itemBuilder: (context, index) {
                  final clearance = widget.clearances[index];
                  return ClearanceCard(
                    clearance: clearance,
                  );
                },
                separatorBuilder: (context, index) => const Gap(8),
              ),
            ),
        ],
      ),
      contentPadding: const EdgeInsets.only(
        left: 24,
        right: 24,
        bottom: 8,
        top: 8,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            'OK',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}
