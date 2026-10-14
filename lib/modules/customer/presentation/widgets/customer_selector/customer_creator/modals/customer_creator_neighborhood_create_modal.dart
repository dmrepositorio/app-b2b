// Flutter imports:
import 'package:jslabs_theme/widgets/dialog/base_modal_dialog.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

// Project imports:

import 'package:jslabs_theme/widgets/primitives/base_button.dart';
import 'package:jslabs_theme/widgets/primitives/base_text_form_field.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/modules/customer/presentation/bloc/customer_creator/customer_creator_cubit.dart';
import 'package:app_jspecas/modules/customer/presentation/bloc/customer_creator/customer_creator_state.dart';
import 'package:jslabs_theme/widgets/bottom_sheet/base_modal_bottom_sheet.dart';

class CustomerCreatorNeighborhoodCreateModal extends StatefulWidget {
  const CustomerCreatorNeighborhoodCreateModal({super.key});

  @override
  State<CustomerCreatorNeighborhoodCreateModal> createState() =>
      _CustomerCreatorNeighborhoodCreateModalState();

  static Future<void> show(BuildContext context) async {
    if (MaterialTheme.getScreenSize(context) != ScreenSize.compact) {
      await showDialog(
        context: context,
        builder: (context) => const CustomerCreatorNeighborhoodCreateModal(),
      );
      return;
    }
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => const CustomerCreatorNeighborhoodCreateModal(),
    );
  }
}

class _CustomerCreatorNeighborhoodCreateModalState
    extends State<CustomerCreatorNeighborhoodCreateModal> {
  late final CustomerCreatorCubit cubit;
  late final GlobalKey<FormState> formKey;

  String? name;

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
            title: 'Novo Bairro',
            closeButton: true,
            icon: Icons.add,
            maxWidth: 400,
            child: _form(context),
          );
        }
        return BaseModalBottomSheet(
          icon: Icons.add,
          title: 'Novo Bairro',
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
          BaseTextFormField(
            hintText: 'Digite o nome do bairro',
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
          const Gap(16),
          BaseButton(
            child: Text(
              'Salvar',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onPrimary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                await cubit.saveNeighborhood(name: name!);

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
