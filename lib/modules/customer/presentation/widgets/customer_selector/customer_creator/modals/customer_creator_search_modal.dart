import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';

// Project imports:

import 'package:jslabs_theme/widgets/primitives/base_text_form_field.dart';
import 'package:app_jspecas/modules/address/data/models/city_model.dart';
import 'package:app_jspecas/modules/address/data/models/federal_unit_model.dart';
import 'package:app_jspecas/modules/address/data/models/neighborhood_model.dart';
import 'package:app_jspecas/modules/address/data/models/street_address_model.dart';
import 'package:app_jspecas/modules/address/data/models/street_adress_type_model.dart';
import 'package:app_jspecas/modules/address/domain/entities/city.dart';
import 'package:app_jspecas/modules/address/domain/entities/federal_unit.dart';
import 'package:app_jspecas/modules/address/domain/entities/neighborhood.dart';
import 'package:app_jspecas/modules/address/domain/entities/street_address.dart';
import 'package:app_jspecas/modules/address/domain/entities/street_address_type.dart';
import 'package:app_jspecas/modules/customer/presentation/bloc/customer_creator/customer_creator_cubit.dart';
import 'package:app_jspecas/modules/customer/presentation/bloc/customer_creator/customer_creator_state.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_selector/customer_selector_shimmer.dart';
import 'package:jslabs_theme/widgets/bottom_sheet/base_modal_bottom_sheet.dart';

enum CustomerCreatorStage {
  details,
  address,
  complement,
}

extension CustomerCreatorStageExtension on CustomerCreatorStage {
  IconData get icon {
    switch (this) {
      case CustomerCreatorStage.details:
        return Icons.person_outline;
      case CustomerCreatorStage.address:
        return Icons.location_on_outlined;
      case CustomerCreatorStage.complement:
        return Icons.check_circle_outline_outlined;
    }
  }
}

class CustomerCreatorSearchModal<T> extends StatefulWidget {
  final String title;
  final String? initialSearchValue;
  final String hintSearchText;
  final IconData icon;
  final Function(String query) onSearchChanged;
  final List<T> items;
  final Function(T value) onItemTap;
  final Widget? suffixWidget;

  const CustomerCreatorSearchModal({
    super.key,
    required this.title,
    required this.onSearchChanged,
    required this.items,
    required this.onItemTap,
    this.hintSearchText = 'Buscar...',
    this.icon = Icons.person_add_alt_1_outlined,
    this.initialSearchValue,
    this.suffixWidget,
  });

  @override
  State<CustomerCreatorSearchModal> createState() =>
      _CustomerCreatorSearchModalState<T>();

  static Future<void> show<T>(
    BuildContext context, {
    required String title,
    required Function(String query) onSearchChanged,
    required List<T> items,
    required Function(T value) onItemTap,
    String hintSearchText = 'Buscar...',
    IconData icon = Icons.person_add_alt_1_outlined,
    String? initialSearchValue,
    Widget? suffixWidget,
  }) async {
    await showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => CustomerCreatorSearchModal<T>(
        title: title,
        onSearchChanged: onSearchChanged,
        items: items,
        onItemTap: onItemTap,
        hintSearchText: hintSearchText,
        icon: icon,
        initialSearchValue: initialSearchValue,
        suffixWidget: suffixWidget,
      ),
    );
  }
}

class _CustomerCreatorSearchModalState<T>
    extends State<CustomerCreatorSearchModal<T>> {
  late final CustomerCreatorCubit cubit;
  late final TextEditingController searchController;

  @override
  void initState() {
    super.initState();

    cubit = context.read<CustomerCreatorCubit>();

    searchController = TextEditingController(text: widget.initialSearchValue);
  }

  @override
  Widget build(BuildContext context) {
    return BaseModalBottomSheet(
      icon: widget.icon,
      title: widget.title,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BaseTextFormField(
            hintText: widget.hintSearchText,
            controller: searchController,
            prefixIcon: const Icon(
              Icons.search_rounded,
            ),
            onChanged: (value) {
              if (value.isEmpty) return;
              widget.onSearchChanged(value);
            },
            decoration: BaseTextFormFieldDecorationType.outlined,
            suffixWidget: widget.suffixWidget,
          ),
          BlocBuilder<CustomerCreatorCubit, CustomerCreatorState>(
            builder: (context, state) {
              if (state is CustomerCreatorInitial ||
                  widget.items.isEmpty && state is! CustomerCreatorLoading) {
                return const SizedBox.shrink();
              }

              if (state is CustomerCreatorLoading) {
                return const Center(
                  child: CustomerSelectorShimmer(
                    itemCount: 4,
                  ),
                );
              }

              return SizedBox(
                height: 300,
                child: ListView.builder(
                  itemCount: widget.items.length,
                  shrinkWrap: true,
                  itemBuilder: (context, index) {
                    late final String item;
                    switch (widget.items[index].runtimeType) {
                      case StreetAddressType || StreetAddressTypeModel:
                        item = (widget.items[index] as StreetAddressType)
                            .description;
                        break;
                      case StreetAddress || StreetAddressModel:
                        final String? type =
                            (widget.items[index] as StreetAddress).type;
                        final String title = type != null
                            ? '$type - ${(widget.items[index] as StreetAddress).name}'
                            : (widget.items[index] as StreetAddress).name;
                        item = title;
                        break;
                      case Neighborhood || NeighborhoodModel:
                        item = (widget.items[index] as Neighborhood).name;
                        break;
                      case City || CityModel:
                        item = (widget.items[index] as City).name;
                        break;
                      case FederalUnit || FederalUnitModel:
                        item =
                            '${(widget.items[index] as FederalUnit).initials} - '
                            '${(widget.items[index] as FederalUnit).name}';
                        break;
                      default:
                        item = widget.items[index].toString();
                    }

                    return ListTile(
                      title: Text(
                        item,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      onTap: () {
                        widget.onItemTap(widget.items[index]);
                      },
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
// AbsorbPointer(
//             absorbing: state is CustomerCreatorLoading,
//             child: Column(
//               children: [
//                 EasyStepper(
//                   showLoadingAnimation: false,
//                   steppingEnabled: true,
//                   showTitle: false,
//                   direction: Axis.horizontal,
//                   internalPadding: 12,
//                   activeStepBackgroundColor: Theme.of(context).colorScheme.secondary,
//                   unreachedStepBackgroundColor: Theme.of(context).colorScheme.outline,
//                   finishedStepBackgroundColor: Theme.of(context).colorScheme.secondary,
//                   finishedStepIconColor: Theme.of(context).colorScheme.surface,
//                   activeStepIconColor: Theme.of(context).colorScheme.surface,
//                   // unreachedStepIconColor: Theme.of(context).colorScheme.secondary,
//                   showStepBorder: false,
//                   padding: const EdgeInsets.all(0),
//                   lineStyle: const LineStyle(
//                     lineThickness: 4,
//                     lineType: LineType.normal,
//                     defaultLineColor: Theme.of(context).colorScheme.outline,
//                     finishedLineColor: Theme.of(context).colorScheme.secondary,
//                   ),
//                   activeStep: cubit.stage.index,
//                   onStepReached: (index) {
//                     // changeStage(CustomerCreatorStage.values[index]);
//                     if (cubit.detailsFormKey.currentState != null) {
//                       cubit.detailsFormKey.currentState!.validate();
//                     }
//                     cubit.carouselController.animateToPage(index);
//                   },
//                   steps: CustomerCreatorStage.values
//                       .map(
//                         (stepType) => EasyStep(
//                           // this controls whether the user can skip steps or not
//                           // enabled: cubit.stepperIndex >= stepType.index,
//                           enabled: true,
//                           activeIcon: Icon(
//                             CustomerCreatorStage.values[stepType.index].icon,
//                             size: 9,
//                           ),
//                           icon: Icon(
//                             CustomerCreatorStage.values[stepType.index].icon,
//                             size: 9,
//                           ),
//                         ),
//                       )
//                       .toList(),
//                 ),
//                 SizedBox(
//                   height: 450,
//                   child: CarouselSlider(
//                     carouselController: cubit.carouselController,
//                     options: CarouselOptions(
//                       viewportFraction: 1,
//                       enableInfiniteScroll: false,
//                       height: double.infinity,
//                       initialPage: cubit.stage.index,
//                       enlargeCenterPage: true,
//                       onPageChanged: (index, _) {
//                         cubit.changeStage(CustomerCreatorStage.values[index],
//                             animate: false);
//                       },
//                     ),
//                     items: const [
//                       CustomerCreatorDetails(),
//                       CustomerCreatorAddress(),
//                       CustomerCreatorComplement(),
//                     ],
//                   ),
//                 ),
//                 // const Row(
//                 //   children: [
//                 //     Expanded(
//                 //         flex: 2,
//                 //         child: BaseTextFormField(
//                 //           labelText: 'CPF/CNPJ',
//                 //           hintText: 'CPF/CNPJ',
//                 //           decoration: BaseTextFormFieldDecorationType.outlined,
//                 //         )),
//                 //     Gap(16),
//                 //     Expanded(
//                 //       child: BaseDropdownButtonFormField(
//                 //         labelText: 'Tipo de Pessoa',
//                 //         hintText: 'Tipo de Pessoa',
//                 //         value: 'F',
//                 //         items: [
//                 //           DropdownMenuItem(
//                 //             value: 'F',
//                 //             child: Text('Física'),
//                 //           ),
//                 //           DropdownMenuItem(
//                 //             value: 'J',
//                 //             child: Text('Jurídica'),
//                 //           ),
//                 //         ],
//                 //       ),
//                 //     ),
//                 //   ],
//                 // ),
//                 // const Gap(16),
//                 // const BaseTextFormField(
//                 //   labelText: 'Nome/Razão Social',
//                 //   hintText: 'Nome/Razão Social',
//                 //   decoration: BaseTextFormFieldDecorationType.outlined,
//                 // ),
//                 // const Gap(16),
//                 // const BaseTextFormField(
//                 //   labelText: 'E-mail',
//                 //   hintText: 'E-mail',
//                 //   decoration: BaseTextFormFieldDecorationType.outlined,
//                 // ),
//                 // const Gap(16),
//                 // const BaseTextFormField(
//                 //   labelText: 'Telefone',
//                 //   hintText: 'Telefone',
//                 //   decoration: BaseTextFormFieldDecorationType.outlined,
//                 // ),
//                 // const Gap(16),
//                 // Align(
//                 //   alignment: Alignment.centerLeft,
//                 //   child: Text(
//                 //     'Endereço',
//                 //     style: Theme.of(context).textTheme.bodyMedium?.copyWith(
//                 //       fontSize: 20,
//                 //     ),
//                 //   ),
//                 // ),
//                 // const Gap(16),
//                 // BaseTextFormField(
//                 //   labelText: 'CEP',
//                 //   hintText: 'CEP',
//                 //   suffixWidget: IconButton(
//                 //     icon: const Icon(
//                 //       Icons.search_rounded,
//                 //       color: Theme.of(context).colorScheme.primary,
//                 //     ),
//                 //     onPressed: () {},
//                 //   ),
//                 //   decoration: BaseTextFormFieldDecorationType.outlined,
//                 // ),
//               ],
//             ),
//           ),
