// Flutter imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:gap/gap.dart';

// Project imports:

import 'package:jslabs_theme/widgets/primitives/base_list_tile_text_info.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_company_storage.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_storage_availability.dart';
import 'package:jslabs_theme/widgets/bottom_sheet/base_modal_bottom_sheet.dart';

class ProductStorageAvailabilityModal extends StatefulWidget {
  final ProductStorageAvailability? productStorageAvailability;

  const ProductStorageAvailabilityModal({
    super.key,
    required this.productStorageAvailability,
  });

  @override
  State<ProductStorageAvailabilityModal> createState() =>
      _ProductStorageAvailabilityModalState();

  static Future<void> show(
    BuildContext context, {
    required ProductStorageAvailability? productStorageAvailability,
  }) async {
    await showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => ProductStorageAvailabilityModal(
        productStorageAvailability: productStorageAvailability,
      ),
    );
  }
}

class _ProductStorageAvailabilityModalState
    extends State<ProductStorageAvailabilityModal> {
  ProductStorageAvailability? get productStorageAvailability =>
      widget.productStorageAvailability;
  List<ProductCompanyStorage> get companyStorages {
    // Clone the list to avoid modifying the original list
    var sortedList = List<ProductCompanyStorage>.from(
        productStorageAvailability!.companyStorages);
    // Sort the cloned list bring the greater available to the top
    sortedList.sort((a, b) {
      return b.available.compareTo(a.available);
    });
    // Return the sorted list
    return sortedList;
  }

  @override
  Widget build(BuildContext context) {
    return BaseModalBottomSheet(
      icon: Icons.pallet,
      title: 'Estoque do Produto',
      subtitleWidget: Padding(
        padding: const EdgeInsets.only(top: 4.0),
        child: Row(
          children: [
            RichText(
              text: TextSpan(
                text: 'Total Disponível: ',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 14,
                    ),
                children: [
                  TextSpan(
                    text: productStorageAvailability?.totalAvailable.toString(),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                  ),
                ],
              ),
            ),
            const Gap(12),
            RichText(
              text: TextSpan(
                text: 'Total Reservado: ',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 14,
                    ),
                children: [
                  TextSpan(
                    text: productStorageAvailability?.totalReserved.toString(),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      child: productStorageAvailability == null
          ? const Text('Nenhum dado disponível')
          : SizedBox(
              height: MediaQuery.of(context).size.height * 0.5,
              child: companyStorages.isEmpty
                  ? Center(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.pallet,
                            size: 56,
                            color: Theme.of(context)
                                .colorScheme
                                .secondaryContainer,
                          ),
                          const Gap(16),
                          Text(
                            'Nenhum estoque disponível',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .secondaryContainer,
                                      fontSize: 20,
                                    ),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      itemCount: companyStorages.length,
                      itemBuilder: (context, index) {
                        final item = companyStorages[index];
                        return ExpansionTile(
                          backgroundColor:
                              Theme.of(context).colorScheme.surface,
                          collapsedBackgroundColor:
                              Theme.of(context).colorScheme.surface,
                          initiallyExpanded: false,
                          enabled: !(getIt<MenuCubit>().user?.profile?.isB2B ??
                              false),

                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                              color: Theme.of(context).colorScheme.outline,
                            ),
                          ),
                          collapsedShape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                              color: Theme.of(context).colorScheme.outline,
                            ),
                          ),
                          iconColor: Theme.of(context).colorScheme.primary,
                          collapsedIconColor:
                              Theme.of(context).colorScheme.primary,
                          // trailing: const Icon(
                          //   LucideIcons.chevronDown,
                          //   color: Theme.of(context).colorScheme.primary,
                          // ),

                          tilePadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                          ),

                          childrenPadding: const EdgeInsets.only(
                            left: 14,
                            right: 14,
                            bottom: 14,
                          ),
                          title: Text(
                            (getIt<MenuCubit>().user?.profile?.isB2B ?? false)
                                ? item.shortCompanyName
                                : '${item.companyId} - ${item.shortCompanyName}',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          subtitle: Row(
                            children: [
                              RichText(
                                text: TextSpan(
                                  text: 'Disponível: ',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface,
                                        fontSize: 14,
                                      ),
                                  children: [
                                    TextSpan(
                                      text: item.available.toString(),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .primary,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              const Gap(8),
                              RichText(
                                text: TextSpan(
                                  text: 'Reservado: ',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface,
                                        fontSize: 14,
                                      ),
                                  children: [
                                    TextSpan(
                                      text: item.reserved.toString(),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .primary,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          expandedCrossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            BaseListTileTextInfo(
                              field: 'Código Local',
                              value: item.locationId.toString(),
                              horizontal: true,
                              dense: true,
                            ),
                            BaseListTileTextInfo(
                              field: 'Nome Local',
                              value: item.locationDescription,
                              horizontal: true,
                              dense: true,
                            ),
                            BaseListTileTextInfo(
                              field: 'Tipo',
                              value: item.type,
                              horizontal: true,
                              dense: true,
                            ),
                            BaseListTileTextInfo(
                              field: 'Autoridade',
                              value: item.authority,
                              horizontal: true,
                              dense: true,
                            ),
                            BaseListTileTextInfo(
                              field: 'Data de Atualização',
                              value: item.updatedAt.toString(),
                              horizontal: true,
                              dense: true,
                            ),
                          ],
                        );
                      },
                      separatorBuilder: (context, index) => const Gap(8),
                    ),
            ),
    );
  }
}
