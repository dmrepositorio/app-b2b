import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/data/models/negotiation_model.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/domain/entities/negotiation.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class NegotiationChoice {
  final String description;
  final List<num> subNegotiationIds;
  List<Negotiation> installments;
  List<Negotiation> allInstallments;

  NegotiationChoice({
    required this.description,
    required this.subNegotiationIds,
    this.installments = const [],
    this.allInstallments = const [],
  });

  String get compactDescription {
    if (description.length > 16 && RegExp(r'\d').hasMatch(description)) {
      return '${description.substring(0, 9)}...${description.substring(description.length - 9)}';
    }
    return description;
  }

  factory NegotiationChoice.fromJson(Map<String, dynamic> json) {
    return NegotiationChoice(
      description: json['description'],
      subNegotiationIds: List<num>.from(json['subNegotiationIds']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'description': description,
      'subNegotiationIds': subNegotiationIds,
      'installments': installments
          .map((installment) =>
              NegotiationModel.fromEntity(entity: installment).toJson())
          .toList(),
      'allInstallments': allInstallments
          .map((installment) =>
              NegotiationModel.fromEntity(entity: installment).toJson())
          .toList(),
    };
  }
}

class NegotiationChoiceCard extends StatelessWidget {
  final NegotiationChoice negotiationChoice;
  final Function(NegotiationChoice choice) onSelected;
  final bool isSelected;
  final bool isCompact;
  const NegotiationChoiceCard({
    super.key,
    required this.negotiationChoice,
    required this.onSelected,
    required this.isSelected,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isCompact) {
      return FilterChip(
        label: Text(negotiationChoice.description),
        selected: isSelected,
        onSelected: (selected) {
          if (selected) {
            onSelected(negotiationChoice);
          }
        },
      );
    } else {
      return InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () {
          onSelected(negotiationChoice);
        },
        child: Container(
          padding: const EdgeInsets.all(8),
          width: 120,
          decoration: BoxDecoration(
            color: isSelected
                ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
                : Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.outline,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                height: 30,
                child: Helpers.mapNegotiationToPaymentIcon(
                  negotiationChoice.installments.isNotEmpty
                      ? negotiationChoice.installments.first.negotiationId
                      : negotiationChoice.subNegotiationIds.first,
                ),
              ),
              const Gap(8),
              Text(
                negotiationChoice.description,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isSelected
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.onSurface,
                    ),
              ),
            ],
          ),
        ),
      );
    }
  }
}
