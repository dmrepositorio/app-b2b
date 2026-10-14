// Flutter imports:
import 'package:jslabs_theme/widgets/dialog/base_modal_dialog.dart';
import 'package:jslabs_theme/widgets/primitives/base_overlay.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

// Project imports:

import 'package:jslabs_theme/widgets/primitives/base_button.dart';
import 'package:jslabs_theme/widgets/primitives/base_form_field.dart';
import 'package:jslabs_theme/widgets/primitives/base_text_form_field.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/modules/address/domain/entities/federal_unit.dart';
import 'package:app_jspecas/modules/customer/presentation/bloc/customer_creator/customer_creator_cubit.dart';
import 'package:app_jspecas/modules/customer/presentation/bloc/customer_creator/customer_creator_state.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_selector/customer_creator/modals/customer_creator_search_modal.dart';
import 'package:jslabs_theme/widgets/bottom_sheet/base_modal_bottom_sheet.dart';

class CustomerCreatorCityCreateModal extends StatefulWidget {
  const CustomerCreatorCityCreateModal({super.key});

  @override
  State<CustomerCreatorCityCreateModal> createState() =>
      _CustomerCreatorCityCreateModalState();

  static Future<void> show(BuildContext context) async {
    if (MaterialTheme.getScreenSize(context) != ScreenSize.compact) {
      await showDialog(
        context: context,
        builder: (context) => const CustomerCreatorCityCreateModal(),
      );
      return;
    }

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => const CustomerCreatorCityCreateModal(),
    );
  }
}

class _CustomerCreatorCityCreateModalState
    extends State<CustomerCreatorCityCreateModal> {
  late final CustomerCreatorCubit cubit;
  late final GlobalKey<FormState> formKey;

  String? name;
  String? federalUnitId;
  String? federalUnitName;

  @override
  void initState() {
    super.initState();
    cubit = context.read<CustomerCreatorCubit>();
    formKey = GlobalKey<FormState>();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CustomerCreatorCubit, CustomerCreatorState>(
      builder: (contextm, state) {
        if (MaterialTheme.getScreenSize(context) != ScreenSize.compact) {
          return BaseModalDialog(
            icon: Icons.add,
            title: 'Nova Cidade',
            maxWidth: MediaQuery.sizeOf(context).width * 0.3,
            closeButton: true,
            child: _form(context),
          );
        }

        return BaseModalBottomSheet(
          icon: Icons.add,
          title: 'Nova Cidade',
          isLoading: state is CustomerCreatorLoading,
          child: _form(context),
        );
      },
    );
  }

  Widget _form(BuildContext context) {
    final router = GoRouter.of(context);

    return Form(
      key: formKey,
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: BaseOverlay(
                  dropdownWidth: 300,
                  overlayChild: CustomerCreatorSearchModal(
                    title: 'Buscar UF',
                    items: cubit.filteredFederalUnits,
                    onSearchChanged: cubit.onFederalUnitSearch,
                    onItemTap: (value) {
                      federalUnitId = value.id.toString();
                      federalUnitName = value.name;
                      setState(() {});
                      formKey.currentState!.validate();
                    },
                  ),
                  child: BaseFormField(
                    labelText: 'UF',
                    hintText: 'Selecione a UF',
                    validator: (value) {
                      if (federalUnitId == null || federalUnitId!.isEmpty) {
                        return 'Campo obrigatório';
                      }

                      return null;
                    },
                    initialValue: federalUnitName,
                    onTap: () async {
                      if (MaterialTheme.getScreenSize(context) !=
                          ScreenSize.compact) {
                        return;
                      }
                      await CustomerCreatorSearchModal.show<FederalUnit>(
                        context,
                        title: 'Buscar UF',
                        items: cubit.filteredFederalUnits,
                        onSearchChanged: cubit.onFederalUnitSearch,
                        onItemTap: (value) {
                          federalUnitId = value.id.toString();
                          federalUnitName = value.name;
                          setState(() {});
                          formKey.currentState!.validate();

                          context.pop();
                        },
                      );
                    },
                  ),
                ),
              ),
              const Gap(16),
              Expanded(
                flex: 2,
                child: BaseTextFormField(
                  labelText: 'Nome',
                  hintText: 'Digite o nome da cidade',
                  initialValue: name,
                  decoration: BaseTextFormFieldDecorationType.outlined,
                  validator: (value) {
                    if (value == null ||
                        value.isEmpty ||
                        name == null ||
                        name!.isEmpty) {
                      return 'Campo obrigatório';
                    }

                    return null;
                  },
                  onChanged: (value) {
                    name = value;
                  },
                  onFieldSubmitted: (value) {
                    name = value;
                    formKey.currentState!.validate();
                  },
                ),
              ),
            ],
          ),
          const Gap(16),
          BaseButton(
            child: Text(
              'Salvar',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
            ),
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                await cubit.saveCity(
                  name: name!,
                  federalUnitId: federalUnitId!,
                );

                router.pop();
                router.pop();
              }
            },
          ),
        ],
      ),
    );
  }
}
