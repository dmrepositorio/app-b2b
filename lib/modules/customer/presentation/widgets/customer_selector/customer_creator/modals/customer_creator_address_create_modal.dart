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
import 'package:app_jspecas/modules/address/domain/entities/street_address_type.dart';
import 'package:app_jspecas/modules/customer/presentation/bloc/customer_creator/customer_creator_cubit.dart';
import 'package:app_jspecas/modules/customer/presentation/bloc/customer_creator/customer_creator_state.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_selector/customer_creator/modals/customer_creator_search_modal.dart';
import 'package:jslabs_theme/widgets/bottom_sheet/base_modal_bottom_sheet.dart';

class CustomerCreatorAddressCreateModal extends StatefulWidget {
  const CustomerCreatorAddressCreateModal({super.key});

  @override
  State<CustomerCreatorAddressCreateModal> createState() =>
      _CustomerCreatorAddressCreateModalState();

  static Future<void> show(BuildContext context) async {
    if (MaterialTheme.getScreenSize(context) != ScreenSize.compact) {
      await showDialog(
        context: context,
        builder: (context) => const CustomerCreatorAddressCreateModal(),
      );
      return;
    }

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => const CustomerCreatorAddressCreateModal(),
    );
  }
}

class _CustomerCreatorAddressCreateModalState
    extends State<CustomerCreatorAddressCreateModal> {
  late final CustomerCreatorCubit cubit;
  late final GlobalKey<FormState> formKey;

  String? streetAddressType;
  String? streetAddressTypeDescription;
  String? streetAddress;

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
            maxWidth: MediaQuery.sizeOf(context).width * 0.3,
            closeButton: true,
            title: 'Novo Logradouro',
            child: _form(context),
          );
        }
        return BaseModalBottomSheet(
          icon: Icons.add,
          title: 'Novo Logradouro',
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
                    title: 'Buscar Tipo de Logradouro',
                    items: cubit.filteredStreetAddresses,
                    onSearchChanged: cubit.onStreetAddressTypeSearch,
                    onItemTap: (value) {
                      streetAddressType = value.value;
                      streetAddressTypeDescription = value.description;
                      setState(() {});
                      formKey.currentState!.validate();

                      // context.pop();
                    },
                  ),
                  child: BaseFormField(
                    labelText: 'Tipo',
                    hintText: 'Rua, Avenida, etc.',
                    validator: (value) {
                      if (streetAddressType == null ||
                          streetAddressType!.isEmpty) {
                        return 'Campo obrigatório';
                      }

                      return null;
                    },
                    initialValue: streetAddressTypeDescription,
                    onTap: () async {
                      if (MaterialTheme.getScreenSize(context) !=
                          ScreenSize.compact) {
                        return;
                      }
                      await CustomerCreatorSearchModal.show<StreetAddressType>(
                        context,
                        title: 'Buscar Tipo de Logradouro',
                        items: cubit.filteredStreetAddresses,
                        onSearchChanged: cubit.onStreetAddressTypeSearch,
                        onItemTap: (value) {
                          streetAddressType = value.value;
                          streetAddressTypeDescription = value.description;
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
                  labelText: 'Logradouro',
                  hintText: 'Digite o logradouro',
                  initialValue: streetAddress,
                  decoration: BaseTextFormFieldDecorationType.outlined,
                  validator: (value) {
                    if (value == null ||
                        value.isEmpty ||
                        streetAddress == null ||
                        streetAddress!.isEmpty) {
                      return 'Campo obrigatório';
                    }

                    return null;
                  },
                  onChanged: (value) {
                    streetAddress = value;
                  },
                  onFieldSubmitted: (value) {
                    streetAddress = value;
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
                await cubit.saveStreetAddress(
                  description: streetAddress!,
                  type: streetAddressType!,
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
