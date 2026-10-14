// Dart imports:
import 'dart:developer';

// Flutter imports:
import 'package:jslabs_theme/widgets/primitives/base_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:brasil_fields/brasil_fields.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import 'package:app_jspecas/core/ui/social_ui.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/address/data/models/address_model.dart';
import 'package:app_jspecas/modules/address/data/models/city_model.dart';
import 'package:app_jspecas/modules/address/data/models/federal_unit_model.dart';
import 'package:app_jspecas/modules/address/data/models/neighborhood_model.dart';
import 'package:app_jspecas/modules/address/data/models/street_address_model.dart';
import 'package:app_jspecas/modules/address/domain/entities/address.dart';
import 'package:app_jspecas/modules/address/domain/entities/street_address.dart';
import 'package:app_jspecas/modules/address/domain/entities/street_address_type.dart';
import 'package:app_jspecas/modules/customer/presentation/bloc/customer_creator/customer_creator_cubit.dart';
import 'package:app_jspecas/modules/customer/presentation/bloc/customer_creator/customer_creator_state.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_selector/customer_creator/modals/customer_creator_address_create_modal.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_selector/customer_creator/modals/customer_creator_city_create_modal.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_selector/customer_creator/modals/customer_creator_neighborhood_create_modal.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_selector/customer_creator/modals/customer_creator_search_modal.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_selector/customer_creator/so_form_field.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_selector/customer_creator/stages/details/document_confirm_button.dart';

class CustomerCreatorAddress extends StatefulWidget {
  const CustomerCreatorAddress({super.key});

  @override
  State<CustomerCreatorAddress> createState() => _CustomerCreatorAddressState();
}

class _CustomerCreatorAddressState extends State<CustomerCreatorAddress> {
  late final CustomerCreatorCubit cubit;

  late final FocusNode _postalCodeFocusNode;

  @override
  void initState() {
    super.initState();
    cubit = context.read<CustomerCreatorCubit>();

    _postalCodeFocusNode = FocusNode();

    cubit.getStreetAddressTypes();
    cubit.getFederalUnits();
  }

  @override
  Widget build(BuildContext context) {
    final router = GoRouter.of(context);
    return BlocBuilder<CustomerCreatorCubit, CustomerCreatorState>(
      builder: (context, state) {
        log('CustomerCreatorAddress: ${state.runtimeType}');
        return Form(
          key: cubit.addressFormKey,
          child: Column(
            children: [
              AnimatedCrossFade(
                duration: const Duration(milliseconds: 300),
                crossFadeState:
                    !cubit.isDocumentSet || cubit.iDontKnowPostalCode
                        ? CrossFadeState.showFirst
                        : CrossFadeState.showSecond,
                layoutBuilder:
                    (topChild, topChildKey, bottomChild, bottomChildKey) =>
                        topChild,
                firstChild: const SizedBox.shrink(),
                secondChild: Column(
                  children: [
                    const SoFormSectionTitle('Endereço'),
                    const Gap(16),
                    Form(
                      key: cubit.postalCodeFormKey,
                      child: SoLabeledField(
                        label: 'CEP',
                        child: TextFormField(
                          style: soFieldTextStyle,
                          cursorColor: SoColor.primary,
                          decoration: soFieldDecoration(
                            hint: 'Digite o CEP',
                            suffixConstraints: const BoxConstraints(
                              minWidth: 14,
                              minHeight: 14,
                            ),
                            suffix: DocumentConfirmButton(
                              valid: cubit.isPostalCodeSet,
                              loading: state is CustomerCreatorLoading &&
                                  !state.isDetails,
                              onPressed: () {
                                if (cubit.postalCodeFormKey.currentState!
                                    .validate()) {
                                  cubit.setIsPostalCodeSet(true);
                                  FocusScope.of(context).unfocus();
                                }
                              },
                            ),
                          ),
                          focusNode: _postalCodeFocusNode,
                          keyboardType: TextInputType.number,
                          autofocus: false,
                          validator: (value) {
                            if (value == null ||
                                value.isEmpty ||
                                cubit.postalCode == null ||
                                cubit.postalCode!.isEmpty ||
                                cubit.postalCodeController.text.isEmpty) {
                              return 'Campo obrigatório';
                            }

                            final sanitizedValue =
                                Helpers.sanitizeDocument(value);

                            if (sanitizedValue.length != 8) {
                              return 'CEP inválido';
                            }

                            return null;
                          },
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            CepInputFormatter(),
                          ],
                          controller: cubit.postalCodeController,
                          textInputAction: TextInputAction.next,
                          onChanged: (value) {
                            if (cubit.isPostalCodeSet) {
                              cubit.setIsPostalCodeSet(false);
                            }
                            cubit.setCustomerPostalCode(value);

                            final sanitizedValue =
                                Helpers.sanitizePostalCode(value);

                            if ((sanitizedValue.length == 8) &&
                                cubit.postalCodeFormKey.currentState!
                                    .validate()) {
                              cubit.setIsPostalCodeSet(true);
                            }
                          },
                          onFieldSubmitted: (value) {
                            cubit.setCustomerPostalCode(value);
                            if (cubit.postalCodeFormKey.currentState!
                                .validate()) {
                              cubit.setIsPostalCodeSet(true);
                              FocusScope.of(context).unfocus();
                            }
                          },
                          onTap: () async {
                            if (cubit.hasCustomerAddress ||
                                cubit.hasFoundAddress) {
                              await showDialog(
                                context: context,
                                builder: (context) {
                                  return SoDialog(
                                    title: 'Atenção',
                                    message:
                                        'Existem dados preenchidos, ao alterar o documento os dados serão perdidos. Deseja continuar?',
                                    cancelLabel: 'Cancelar',
                                    onCancel: () {
                                      Navigator.of(context).pop();
                                    },
                                    confirmLabel: 'Limpar',
                                    onConfirm: () {
                                      cubit.clearCustomerAddress();
                                      Navigator.of(context).pop();
                                    },
                                  );
                                },
                              );
                            }
                          },
                        ),
                      ),
                    ),
                    AnimatedCrossFade(
                      duration: const Duration(milliseconds: 300),
                      crossFadeState: !cubit.isPostalCodeSet
                          ? CrossFadeState.showFirst
                          : CrossFadeState.showSecond,
                      layoutBuilder: (topChild, topChildKey, bottomChild,
                              bottomChildKey) =>
                          topChild,
                      firstChild: const SizedBox.shrink(),
                      secondChild: Column(
                        children: [
                          const Gap(16),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: BaseOverlay(
                                  dropdownWidth: 300,
                                  overlayChild: CustomerCreatorSearchModal(
                                    title: 'Buscar Tipo de Logradouro',
                                    items: cubit.filteredStreetAddresses,
                                    onSearchChanged: (query) {
                                      cubit.onStreetAddressTypeSearch(
                                        query,
                                      );
                                    },
                                    onItemTap: (value) {
                                      Address address = AddressModel.fromEntity(
                                              address: cubit.manualAddress)
                                          .copyWith(
                                        streetAddress:
                                            StreetAddressModel.fromEntity(
                                          entity:
                                              cubit.manualAddress.streetAddress,
                                        ).copyWith(
                                          type: value.description,
                                        ),
                                      );

                                      _postalCodeFocusNode.unfocus();

                                      cubit.updateManualAddress(
                                          address: address);
                                    },
                                  ),
                                  child: SoLabeledField(
                                    label: 'Tipo',
                                    child: TextFormField(
                                      style: soFieldTextStyle,
                                      cursorColor: SoColor.primary,
                                      decoration: soFieldDecoration(
                                        hint: 'Rua, Avenida, etc.',
                                      ),
                                      validator: (value) {
                                        if ((cubit.manualAddress.streetAddress
                                                    .type?.isEmpty ??
                                                true) &&
                                            !cubit.hasFoundAddress) {
                                          return 'Campo obrigatório';
                                        }

                                        return null;
                                      },
                                      initialValue:
                                          cubit.initialStreetAddressTypeValue,
                                      readOnly: cubit.hasFoundAddress,
                                      onTap: () async {
                                        if (MaterialTheme.getScreenSize(
                                                context) !=
                                            ScreenSize.compact) {
                                          return;
                                        }

                                        await CustomerCreatorSearchModal.show<
                                            StreetAddressType>(
                                          context,
                                          title: 'Buscar Tipo de Logradouro',
                                          items: cubit.filteredStreetAddresses,
                                          onSearchChanged:
                                              cubit.onStreetAddressTypeSearch,
                                          onItemTap: (value) {
                                            Address address =
                                                AddressModel.fromEntity(
                                                        address:
                                                            cubit.manualAddress)
                                                    .copyWith(
                                              streetAddress:
                                                  StreetAddressModel.fromEntity(
                                                entity: cubit.manualAddress
                                                    .streetAddress,
                                              ).copyWith(
                                                type: value.description,
                                              ),
                                            );

                                            _postalCodeFocusNode.unfocus();

                                            cubit.updateManualAddress(
                                                address: address);

                                            router.pop();
                                          },
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ),
                              const Gap(16),
                              Expanded(
                                flex: 2,
                                child: BaseOverlay(
                                  dropdownWidth: 300,
                                  overlayChild: CustomerCreatorSearchModal(
                                    title: 'Buscar Logradouro',
                                    items: cubit.streetAddresses,
                                    onSearchChanged:
                                        cubit.onStreetAddressSearch,
                                    onItemTap: (value) {
                                      Address address = AddressModel.fromEntity(
                                              address: cubit.manualAddress)
                                          .copyWith(
                                        streetAddress:
                                            StreetAddressModel.fromEntity(
                                          entity:
                                              cubit.manualAddress.streetAddress,
                                        ).copyWith(
                                          id: value.id,
                                          type: value.type,
                                          name: value.name,
                                        ),
                                      );

                                      cubit.updateManualAddress(
                                          address: address);
                                      _postalCodeFocusNode.unfocus();
                                    },
                                    suffixWidget: TextButton(
                                      onPressed: () async {
                                        await CustomerCreatorAddressCreateModal
                                            .show(context);
                                      },
                                      child: Text(
                                        'Novo',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .primary,
                                            ),
                                      ),
                                    ),
                                  ),
                                  child: SoLabeledField(
                                    label: 'Logradouro',
                                    child: TextFormField(
                                      style: soFieldTextStyle,
                                      cursorColor: SoColor.primary,
                                      decoration: soFieldDecoration(
                                        hint: 'Digite o logradouro',
                                        suffix: TextButton(
                                          onPressed: () async {
                                            await CustomerCreatorAddressCreateModal
                                                .show(context);
                                          },
                                          child: Text(
                                            'Novo',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium
                                                ?.copyWith(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .primary,
                                                ),
                                          ),
                                        ),
                                      ),
                                      validator: (value) {
                                        if (cubit.manualAddress.streetAddress
                                                .name.isEmpty &&
                                            !cubit.hasFoundAddress) {
                                          return 'Campo obrigatório';
                                        }

                                        return null;
                                      },
                                      initialValue:
                                          cubit.initialStreetAddressValue,
                                      readOnly: cubit.hasFoundAddress,
                                      onTap: () async {
                                        if (MaterialTheme.getScreenSize(
                                                context) !=
                                            ScreenSize.compact) {
                                          return;
                                        }
                                        await CustomerCreatorSearchModal.show<
                                            StreetAddress>(
                                          context,
                                          title: 'Buscar Logradouro',
                                          items: cubit.streetAddresses,
                                          onSearchChanged:
                                              cubit.onStreetAddressSearch,
                                          onItemTap: (value) {
                                            Address address =
                                                AddressModel.fromEntity(
                                                        address:
                                                            cubit.manualAddress)
                                                    .copyWith(
                                              streetAddress:
                                                  StreetAddressModel.fromEntity(
                                                entity: cubit.manualAddress
                                                    .streetAddress,
                                              ).copyWith(
                                                id: value.id,
                                                type: value.type,
                                                name: value.name,
                                              ),
                                            );

                                            cubit.updateManualAddress(
                                                address: address);
                                            router.pop();
                                            _postalCodeFocusNode.unfocus();
                                          },
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Gap(16),
                          BaseOverlay(
                            dropdownWidth: 300,
                            overlayChild: CustomerCreatorSearchModal(
                              title: 'Buscar Bairro',
                              items: cubit.neighborhoods,
                              onSearchChanged: cubit.onNeighborhoodSearch,
                              onItemTap: (value) {
                                Address address = AddressModel.fromEntity(
                                        address: cubit.manualAddress)
                                    .copyWith(
                                  neighborhood: NeighborhoodModel.fromEntity(
                                          entity:
                                              cubit.manualAddress.neighborhood)
                                      .copyWith(
                                    id: value.id,
                                    name: value.name,
                                  ),
                                );

                                cubit.updateManualAddress(address: address);
                                _postalCodeFocusNode.unfocus();
                              },
                              suffixWidget: TextButton(
                                onPressed: () async {
                                  await CustomerCreatorNeighborhoodCreateModal
                                      .show(
                                    context,
                                  );
                                },
                                child: Text(
                                  'Novo',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary,
                                      ),
                                ),
                              ),
                            ),
                            child: SoLabeledField(
                              label: 'Bairro',
                              child: TextFormField(
                                style: soFieldTextStyle,
                                cursorColor: SoColor.primary,
                                decoration: soFieldDecoration(
                                  hint: 'Digite o bairro',
                                  suffix: TextButton(
                                    onPressed: () async {
                                      await CustomerCreatorNeighborhoodCreateModal
                                          .show(
                                        context,
                                      );
                                    },
                                    child: Text(
                                      'Novo',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .primary,
                                          ),
                                    ),
                                  ),
                                ),
                                validator: (value) {
                                  if (cubit.manualAddress.neighborhood.name
                                          .isEmpty &&
                                      !cubit.hasFoundAddress) {
                                    return 'Campo obrigatório';
                                  }

                                  return null;
                                },
                                initialValue: cubit.initialNeighborhoodValue,
                                readOnly: cubit.hasFoundAddress,
                                onTap: () async {
                                  if (MaterialTheme.getScreenSize(context) !=
                                      ScreenSize.compact) {
                                    return;
                                  }
                                  await CustomerCreatorSearchModal.show(
                                    context,
                                    title: 'Buscar Bairro',
                                    items: cubit.neighborhoods,
                                    onSearchChanged: cubit.onNeighborhoodSearch,
                                    onItemTap: (value) {
                                      Address address = AddressModel.fromEntity(
                                              address: cubit.manualAddress)
                                          .copyWith(
                                        neighborhood:
                                            NeighborhoodModel.fromEntity(
                                          entity:
                                              cubit.manualAddress.neighborhood,
                                        ).copyWith(
                                          id: value.id,
                                          name: value.name,
                                        ),
                                      );

                                      cubit.updateManualAddress(
                                          address: address);
                                      router.pop();
                                      _postalCodeFocusNode.unfocus();
                                    },
                                  );
                                },
                              ),
                            ),
                          ),
                          const Gap(16),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: SoLabeledField(
                                  label: 'Número',
                                  child: TextFormField(
                                    style: soFieldTextStyle,
                                    cursorColor: SoColor.primary,
                                    decoration: soFieldDecoration(
                                      hint: 'Digite o número',
                                    ),
                                    initialValue: cubit.addressNumber,
                                    onChanged: cubit.setCustomerAddressNumber,
                                    onFieldSubmitted: (value) {
                                      cubit.addressFormKey.currentState!
                                          .validate();
                                    },
                                    keyboardType: TextInputType.streetAddress,
                                    textInputAction: TextInputAction.next,
                                  ),
                                ),
                              ),
                              const Gap(16),
                              Expanded(
                                flex: 2,
                                child: SoLabeledField(
                                  label: 'Complemento',
                                  child: TextFormField(
                                    style: soFieldTextStyle,
                                    cursorColor: SoColor.primary,
                                    decoration: soFieldDecoration(
                                      hint: 'Digite o complemento',
                                    ),
                                    initialValue: cubit.addressComplement,
                                    onChanged:
                                        cubit.setCustomerAddressComplement,
                                    onFieldSubmitted: (value) {
                                      cubit.addressFormKey.currentState!
                                          .validate();
                                    },
                                    keyboardType: TextInputType.streetAddress,
                                    textInputAction: TextInputAction.done,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Gap(16),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 2,
                                child: BaseOverlay(
                                  dropdownWidth: 300,
                                  overlayPosition: OverlayPosition.top,
                                  overlayChild: CustomerCreatorSearchModal(
                                    title: 'Buscar Cidade',
                                    items: cubit.cities,
                                    onSearchChanged: cubit.onCitySearch,
                                    onItemTap: (value) {
                                      Address address = AddressModel.fromEntity(
                                        address: cubit.manualAddress,
                                      ).copyWith(
                                        city: CityModel.fromEntity(
                                          entity: cubit.manualAddress.city,
                                        ).copyWith(
                                          id: value.id,
                                          name: value.name,
                                          federalUnitId: value.federalUnitId,
                                        ),
                                      );

                                      cubit.updateManualAddress(
                                          address: address);
                                      _postalCodeFocusNode.unfocus();
                                    },
                                    suffixWidget: TextButton(
                                      onPressed: () async {
                                        await CustomerCreatorCityCreateModal
                                            .show(
                                          context,
                                        );
                                      },
                                      child: Text(
                                        'Novo',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .primary,
                                            ),
                                      ),
                                    ),
                                  ),
                                  child: SoLabeledField(
                                    label: 'Cidade',
                                    child: TextFormField(
                                      style: soFieldTextStyle,
                                      cursorColor: SoColor.primary,
                                      decoration: soFieldDecoration(
                                        hint: 'Digite a cidade',
                                        suffix: TextButton(
                                          onPressed: () async {
                                            await CustomerCreatorCityCreateModal
                                                .show(
                                              context,
                                            );
                                          },
                                          child: Text(
                                            'Novo',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium
                                                ?.copyWith(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .primary,
                                                ),
                                          ),
                                        ),
                                      ),
                                      validator: (value) {
                                        if (cubit.manualAddress.city.name
                                                .isEmpty &&
                                            !cubit.hasFoundAddress) {
                                          return 'Campo obrigatório';
                                        }

                                        return null;
                                      },
                                      initialValue: cubit.initialCityValue,
                                      readOnly: cubit.hasFoundAddress,
                                      onTap: () async {
                                        if (MaterialTheme.getScreenSize(
                                                context) !=
                                            ScreenSize.compact) {
                                          return;
                                        }
                                        await CustomerCreatorSearchModal.show(
                                          context,
                                          title: 'Buscar Cidade',
                                          items: cubit.cities,
                                          onSearchChanged: cubit.onCitySearch,
                                          onItemTap: (value) {
                                            Address address =
                                                AddressModel.fromEntity(
                                                        address:
                                                            cubit.manualAddress)
                                                    .copyWith(
                                              city: CityModel.fromEntity(
                                                entity:
                                                    cubit.manualAddress.city,
                                              ).copyWith(
                                                id: value.id,
                                                name: value.name,
                                                federalUnitId:
                                                    value.federalUnitId,
                                              ),
                                            );

                                            cubit.updateManualAddress(
                                                address: address);
                                            router.pop();
                                            _postalCodeFocusNode.unfocus();
                                          },
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ),
                              const Gap(16),
                              Expanded(
                                child: BaseOverlay(
                                  dropdownWidth: 300,
                                  overlayPosition: OverlayPosition.top,
                                  overlayChild: BlocBuilder<
                                          CustomerCreatorCubit,
                                          CustomerCreatorState>(
                                      builder: (context, state) {
                                    return CustomerCreatorSearchModal(
                                      title: 'Buscar UF',
                                      items: cubit.filteredFederalUnits,
                                      initialSearchValue:
                                          cubit.initialFederalUnitValue,
                                      onSearchChanged:
                                          cubit.onFederalUnitSearch,
                                      onItemTap: (value) {
                                        Address address =
                                            AddressModel.fromEntity(
                                                    address:
                                                        cubit.manualAddress)
                                                .copyWith(
                                          city: CityModel.fromEntity(
                                            entity: cubit.manualAddress.city,
                                          ).copyWith(
                                            federalUnitId: value.id,
                                          ),
                                          federalUnit:
                                              FederalUnitModel.fromEntity(
                                            entity:
                                                cubit.manualAddress.federalUnit,
                                          ).copyWith(
                                            id: value.id,
                                            name: value.name,
                                          ),
                                        );

                                        cubit.updateManualAddress(
                                            address: address);
                                        _postalCodeFocusNode.unfocus();
                                      },
                                    );
                                  }),
                                  child: SoLabeledField(
                                    label: 'UF',
                                    child: TextFormField(
                                      style: soFieldTextStyle,
                                      cursorColor: SoColor.primary,
                                      decoration: soFieldDecoration(
                                        hint: 'Digite a UF',
                                      ),
                                      validator: (value) {
                                        if (cubit.manualAddress.city
                                                    .federalUnitId ==
                                                0 &&
                                            !cubit.hasFoundAddress) {
                                          return 'Campo obrigatório';
                                        }

                                        return null;
                                      },
                                      initialValue:
                                          cubit.initialFederalUnitValue,
                                      readOnly: cubit.hasFoundAddress,
                                      onTap: () async {
                                        if (MaterialTheme.getScreenSize(
                                                context) !=
                                            ScreenSize.compact) {
                                          return;
                                        }
                                        await CustomerCreatorSearchModal.show(
                                          context,
                                          title: 'Buscar UF',
                                          items: cubit.filteredFederalUnits,
                                          onSearchChanged:
                                              cubit.onFederalUnitSearch,
                                          onItemTap: (value) {
                                            Address address =
                                                AddressModel.fromEntity(
                                                        address:
                                                            cubit.manualAddress)
                                                    .copyWith(
                                              city: CityModel.fromEntity(
                                                entity:
                                                    cubit.manualAddress.city,
                                              ).copyWith(
                                                federalUnitId: value.id,
                                              ),
                                              federalUnit:
                                                  FederalUnitModel.fromEntity(
                                                entity: cubit
                                                    .manualAddress.federalUnit,
                                              ).copyWith(
                                                id: value.id,
                                                name: value.name,
                                              ),
                                            );

                                            cubit.updateManualAddress(
                                                address: address);
                                            router.pop();
                                            _postalCodeFocusNode.unfocus();
                                          },
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (cubit.company?.id == 5)
                CheckboxListTile(
                  side: const BorderSide(
                    width: 1.5,
                    color: SoColor.neutral300,
                  ),
                  activeColor: SoColor.primary,
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: const EdgeInsets.all(0),
                  title: const Text('Não sei meu CEP'),
                  value: cubit.iDontKnowPostalCode,
                  onChanged: (value) {
                    if (value == null) {
                      return;
                    }
                    cubit.setIDontKnowPostalCode(value);
                  },
                ),
              // const Row(
              //   children: [
              //     Expanded(child: Basetex),
              //   ],
              // ),
            ],
          ),
        );
      },
    );
  }
}
