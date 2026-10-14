// Flutter imports:
// ignore_for_file: must_be_immutable

import 'package:jslabs_theme/widgets/primitives/base_overlay_v2.dart';
import 'package:jslabs_theme/widgets/responsive/responsive_expandable.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/base_overlay.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/modules/company/presentation/bloc/company_selector_cubit.dart';
import 'package:app_jspecas/modules/company/presentation/bloc/company_selector_state.dart';
import 'package:app_jspecas/modules/company/presentation/widgets/company_selector.dart';

class CompanyIndicator extends StatefulWidget {
  bool isCompact = false;
  CompanyIndicator({super.key, this.isCompact = false});

  @override
  State<CompanyIndicator> createState() => _CompanyIndicatorState();
}

class _CompanyIndicatorState extends State<CompanyIndicator> {
  late final CompanySelectorCubit cubit;
  late final OverlayPortalController _dropdownController =
      OverlayPortalController();
  late final LayerLink _dropdownLink = LayerLink();
  // double? _dropdownWidth;

  @override
  void initState() {
    super.initState();

    cubit = context.read<CompanySelectorCubit>();

    if (cubit.state is CompanySelectorInitial) {
      cubit.loadCompanies();
      cubit.retrieveCompany();
    }
  }

  void _showCompanySelector() {
    showModalBottomSheet(
      isScrollControlled: true,
      showDragHandle: true,
      context: context,
      builder: (context) {
        return const CompanySelector();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CompanySelectorCubit, CompanySelectorState>(
      builder: (context, state) {
        return widget.isCompact
            ? Tooltip(
                message: 'Empresa de estoque',
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: BaseOverlayV2(
                    builder: (context, controller, child) {
                      return InputChip(
                        onPressed: () async {
                          if (MaterialTheme.getScreenSize(context) !=
                              ScreenSize.compact) {
                            if (controller.isOpen) {
                              controller.close();
                            } else {
                              controller.open();
                            }
                            return;
                          }
                          _showCompanySelector();
                        },
                        avatar: Icon(
                          Icons.store_outlined,
                          size: 20,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        label: Row(
                          children: [
                            Text(
                              _getCompanyText(state),
                            ),
                            const Gap(8),
                            Icon(
                              Icons.expand_more_outlined,
                              color: Theme.of(context).colorScheme.primary,
                              size: 20,
                            ),
                          ],
                        ),
                      );
                    },
                    overlayChildren: const [
                      SizedBox(
                        width: 400,
                        child: CompanySelector(),
                      ),
                    ],
                  ),
                ),
              )
            : Tooltip(
                message: 'Empresa de estoque',
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () async {
                      _showCompanySelector();
                    },
                    child: BaseOverlay(
                      dropdownController: _dropdownController,
                      dropdownLink: _dropdownLink,
                      dropdownWidth: 400,
                      overlayPosition: OverlayPosition.left,
                      overlayChild: const CompanySelector(),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Icon(
                            Icons.store_outlined,
                            color: Theme.of(context).colorScheme.primary,
                            size: 28,
                          ),
                          const Gap(8),
                          ResponsiveExpandable(
                            expands: MaterialTheme.getScreenSize(context) ==
                                ScreenSize.compact,
                            child: Text(
                              _getCompanyText(state),
                              style: Theme.of(context).textTheme.bodyLarge,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          // const Spacer(),
                          const Gap(8),
                          Icon(
                            Icons.expand_more_outlined,
                            color: Theme.of(context).colorScheme.primary,
                            size: 28,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
      },
    );
  }

  String _getCompanyText(CompanySelectorState state) {
    if (state is CompanySelectorLoading) {
      return state.lastSelectedCompany?.shortName ?? 'Carregando empresa...';
    }

    if (cubit.selectedCompany == null) {
      return 'Selecione uma empresa';
    }

    return cubit.selectedCompany!.shortName;
  }
}
