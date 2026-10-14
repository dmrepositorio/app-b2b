// Dart imports:
import 'dart:developer';

// Flutter imports:
import 'package:app_jspecas/modules/seller/domain/entities/seller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:brasil_fields/brasil_fields.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:gap/gap.dart';

// Project imports:
import 'package:app_jspecas/core/ui/social_ui.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer.dart';
import 'package:app_jspecas/modules/customer/presentation/bloc/customer_creator/customer_creator_cubit.dart';
import 'package:app_jspecas/modules/customer/presentation/bloc/customer_creator/customer_creator_state.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_selector/customer_creator/so_form_field.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_selector/customer_creator/stages/details/document_confirm_button.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_state.dart';

class CustomerCreatorDetails extends StatefulWidget {
  final bool showTitle;
  final bool autoFill;
  final PersonType? enforcePersonType;
  const CustomerCreatorDetails({
    super.key,
    this.showTitle = true,
    this.autoFill = false,
    this.enforcePersonType,
  });

  @override
  State<CustomerCreatorDetails> createState() => _CustomerCreatorDetailsState();
}

class _CustomerCreatorDetailsState extends State<CustomerCreatorDetails> {
  String get _documentLabel {
    if (widget.enforcePersonType == PersonType.physical) {
      return 'CPF';
    } else if (widget.enforcePersonType == PersonType.legal) {
      return 'CNPJ';
    }
    return 'CPF/CNPJ';
  }

  String get _documentHint {
    if (widget.enforcePersonType == PersonType.physical) {
      return 'Digite o CPF';
    } else if (widget.enforcePersonType == PersonType.legal) {
      return 'Digite o CNPJ';
    }
    return 'Digite o CPF/CNPJ';
  }

  String? _documentValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Campo obrigatório';
    }

    final sanitizedValue = Helpers.sanitizeDocument(value);

    if (widget.enforcePersonType == PersonType.physical &&
        sanitizedValue.length != 11 &&
        UtilBrasilFields.isCPFValido(sanitizedValue) == false) {
      return 'CPF inválido';
    }

    if (widget.enforcePersonType == PersonType.legal &&
        sanitizedValue.length != 14 &&
        UtilBrasilFields.isCNPJValido(sanitizedValue) == false) {
      return 'CNPJ inválido';
    }

    if (sanitizedValue.length != 11 &&
        sanitizedValue.length != 14 &&
        UtilBrasilFields.isCPFValido(sanitizedValue) == false &&
        UtilBrasilFields.isCNPJValido(sanitizedValue) == false) {
      return 'CPF/CNPJ inválido';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CustomerCreatorCubit>();
    final menuCubit = context.read<MenuCubit>();
    return BlocBuilder<CustomerCreatorCubit, CustomerCreatorState>(
      builder: (context, state) {
        return Form(
          key: cubit.detailsFormKey,
          child: Column(
            children: [
              if (widget.showTitle) ...[
                const SoFormSectionTitle('Dados do Parceiro'),
                const Gap(16),
              ],
              Form(
                key: cubit.documentFormKey,
                child: SoLabeledField(
                  label: _documentLabel,
                  child: TextFormField(
                    style: soFieldTextStyle,
                    cursorColor: SoColor.primary,
                    keyboardType: TextInputType.number,
                    controller: cubit.documentController,
                    validator: (value) => _documentValidator(value),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      if (widget.enforcePersonType == PersonType.physical)
                        CpfInputFormatter()
                      else if (widget.enforcePersonType == PersonType.legal)
                        CnpjInputFormatter()
                      else
                        CpfOuCnpjFormatter()
                    ],
                    onChanged: (value) {
                      if (cubit.isDocumentSet) {
                        cubit.setIsDocumentSet(false,
                            autoFill: widget.autoFill);
                      }

                      cubit.setCustomerDocument(value);

                      final sanitizedValue = Helpers.sanitizeDocument(value);

                      if ((sanitizedValue.length == 11) ||
                          (sanitizedValue.length == 14)) {
                        cubit.documentFormKey.currentState!.validate();
                        cubit.setIsDocumentSet(
                          true,
                          autoFill: widget.autoFill,
                          enforcePersonType: widget.enforcePersonType,
                        );
                      }
                    },
                    onFieldSubmitted: (value) {
                      if (!cubit.documentFormKey.currentState!.validate()) {
                        return;
                      }
                      cubit.setCustomerDocument(value);
                      cubit.setIsDocumentSet(true, autoFill: widget.autoFill);
                      FocusScope.of(context).unfocus();
                    },
                    // onTap: () async {
                    //   if (cubit.hasCustomerDetail) {
                    //     await showDialog(
                    //       context: context,
                    //       builder: (context) {
                    //         return AlertDialog(
                    //           title: const Text('Atenção'),
                    //           content: const Text(
                    //             'Existem dados preenchidos, ao alterar o documento os dados serão perdidos. Deseja continuar?',
                    //           ),
                    //           actions: [
                    //             TextButton(
                    //               onPressed: () {
                    //                 Navigator.of(context).pop();
                    //               },
                    //               child: const Text('Cancelar'),
                    //             ),
                    //             TextButton(
                    //               onPressed: () {
                    //                 cubit.clearCustomer();
                    //                 Navigator.of(context).pop();
                    //               },
                    //               child: const Text('Limpar'),
                    //             ),
                    //           ],
                    //         );
                    //       },
                    //     );
                    //   }
                    // },
                    decoration: soFieldDecoration(
                      hint: _documentHint,
                      suffixConstraints: const BoxConstraints(
                        minWidth: 14,
                        minHeight: 14,
                      ),
                      suffix: DocumentConfirmButton(
                        valid: cubit.isDocumentSet,
                        loading:
                            state is CustomerCreatorLoading && state.isDetails,
                        onPressed: () {
                          if (!cubit.documentFormKey.currentState!.validate()) {
                            return;
                          }
                          cubit.setIsDocumentSet(true,
                              autoFill: widget.autoFill);
                          FocusScope.of(context).unfocus();
                        },
                      ),
                    ),
                  ),
                ),
              ),
              const Gap(16),
              SoLabeledField(
                label: cubit.personType == PersonType.physical
                    ? 'Nome'
                    : 'Razão Social',
                child: TextFormField(
                  controller: cubit.nameController,
                  style: soFieldTextStyle,
                  cursorColor: SoColor.primary,
                  decoration: soFieldDecoration(
                    hint: cubit.personType == PersonType.physical
                        ? 'Digite o nome'
                        : 'Digite a razão social',
                  ),
                  textInputAction: TextInputAction.next,
                  // initialValue: cubit.personType == PersonType.physical
                  //     ? cubit.name
                  //     : cubit.corporateName,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Campo obrigatório';
                    }

                    return null;
                  },
                  onChanged: (value) {
                    if (cubit.personType == PersonType.physical) {
                      cubit.setCustomerName(value);
                    }
                    cubit.setCustomerCorporateName(value);
                  },
                  onFieldSubmitted: (value) {
                    cubit.detailsFormKey.currentState!.validate();
                    if (cubit.personType == PersonType.physical) {
                      cubit.setCustomerName(value);
                    }
                    cubit.setCustomerCorporateName(value);
                  },
                ),
              ),
              const Gap(16),
              SoLabeledField(
                label: 'E-mail',
                child: TextFormField(
                  controller: cubit.emailController,
                  style: soFieldTextStyle,
                  cursorColor: SoColor.primary,
                  decoration: soFieldDecoration(hint: 'Digite o e-mail'),
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  // initialValue: cubit.email,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Campo obrigatório';
                    }

                    if (!RegExp(
                      r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                      caseSensitive: false,
                      multiLine: false,
                    ).hasMatch(value)) {
                      return 'E-mail inválido';
                    }

                    return null;
                  },
                  inputFormatters: [
                    FilteringTextInputFormatter.singleLineFormatter,
                  ],
                  onChanged: cubit.setCustomerEmail,
                  onFieldSubmitted: (value) {
                    cubit.detailsFormKey.currentState!.validate();
                  },
                ),
              ),
              const Gap(16),
              SoLabeledField(
                label: 'Telefone',
                child: TextFormField(
                  controller: cubit.phoneController,
                  style: soFieldTextStyle,
                  cursorColor: SoColor.primary,
                  decoration: soFieldDecoration(hint: 'Digite o telefone'),
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Campo obrigatório';
                    }

                    final sanitizedValue = value.replaceAll(RegExp(r'\D'), '');

                    log(sanitizedValue);

                    if (sanitizedValue.length < 10) {
                      return 'Telefone inválido';
                    }

                    return null;
                  },
                  // initialValue: cubit.phone,
                  onChanged: cubit.setCustomerPhone,
                  onFieldSubmitted: (value) {
                    cubit.detailsFormKey.currentState!.validate();
                  },
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    TelefoneInputFormatter(),
                  ],
                ),
              ),
              const Gap(16),
              BlocBuilder<MenuCubit, MenuState>(
                builder: (context, state) {
                  return AnimatedCrossFade(
                    duration: const Duration(milliseconds: 300),
                    crossFadeState: menuCubit.isFestaDoCaminhoneiroEvent
                        ? CrossFadeState.showFirst
                        : CrossFadeState.showSecond,
                    layoutBuilder:
                        (topChild, topChildKey, bottomChild, bottomChildKey) =>
                            topChild,
                    firstChild: Column(
                      children: [
                        CheckboxListTile(
                          side: const BorderSide(
                            width: 1.5,
                            color: SoColor.neutral300,
                          ),
                          activeColor: SoColor.primary,
                          controlAffinity: ListTileControlAffinity.leading,
                          contentPadding: const EdgeInsets.all(0),
                          title: const Text('Evento Festa do Caminhoneiro?'),
                          value: cubit.isFestaDoCaminhoneiro,
                          onChanged: (value) {
                            if (value == null) {
                              return;
                            }
                            cubit.setIsFestaDoCaminhoneiro(value);
                          },
                        ),
                        const Gap(16),
                        AnimatedCrossFade(
                          duration: const Duration(milliseconds: 300),
                          crossFadeState: cubit.isFestaDoCaminhoneiro &&
                                  menuCubit.isFestaDoCaminhoneiroEvent
                              ? CrossFadeState.showFirst
                              : CrossFadeState.showSecond,
                          layoutBuilder: (topChild, topChildKey, bottomChild,
                                  bottomChildKey) =>
                              topChild,
                          firstChild: Column(
                            children: [
                              SoLabeledField(
                                label: 'Rede Social',
                                child: TextFormField(
                                  style: soFieldTextStyle,
                                  cursorColor: SoColor.primary,
                                  keyboardType: TextInputType.url,
                                  onChanged: cubit.setSocialNetwork,
                                  onFieldSubmitted: (value) {
                                    cubit.detailsFormKey.currentState!
                                        .validate();
                                  },
                                  decoration: soFieldDecoration(
                                    hint: 'Digite a rede social',
                                    suffix: Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: DropdownButton<String>(
                                        value: cubit.socialNetworkType,
                                        underline: const SizedBox.shrink(),
                                        style: const TextStyle(
                                          fontFamily: soFontFamily,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: SoColor.ink,
                                        ),
                                        icon: const Icon(
                                          Icons.keyboard_arrow_down_outlined,
                                          color: SoColor.muted,
                                        ),
                                        onChanged: (value) {
                                          if (value == null) {
                                            return;
                                          }
                                          cubit.setSocialNetworkType(value);
                                        },
                                        items: const [
                                          DropdownMenuItem(
                                            value: 'Facebook',
                                            child: Text('Facebook'),
                                          ),
                                          DropdownMenuItem(
                                            value: 'Instagram',
                                            child: Text('Instagram'),
                                          ),
                                          DropdownMenuItem(
                                            value: 'Twitter',
                                            child: Text('Twitter'),
                                          ),
                                          DropdownMenuItem(
                                            value: 'LinkedIn',
                                            child: Text('LinkedIn'),
                                          ),
                                          DropdownMenuItem(
                                            value: 'Outro',
                                            child: Text('Outro'),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const Gap(16),
                              SoLabeledField(
                                label: 'Marca do Caminhão',
                                child: TextFormField(
                                  style: soFieldTextStyle,
                                  cursorColor: SoColor.primary,
                                  decoration: soFieldDecoration(
                                    hint: 'Digite a marca do caminhão',
                                  ),
                                  onChanged: cubit.setTruckBrand,
                                  onFieldSubmitted: (value) {
                                    cubit.detailsFormKey.currentState!
                                        .validate();
                                  },
                                ),
                              )
                            ],
                          ),
                          secondChild: const SizedBox.shrink(),
                        ),
                      ],
                    ),
                    secondChild: const SizedBox.shrink(),
                  );
                },
              ),
              AnimatedCrossFade(
                duration: const Duration(milliseconds: 300),
                crossFadeState: !(cubit.isDocumentSet)
                    ? CrossFadeState.showFirst
                    : CrossFadeState.showSecond,
                layoutBuilder:
                    (topChild, topChildKey, bottomChild, bottomChildKey) =>
                        topChild,
                firstChild: const SizedBox.shrink(),
                secondChild: Column(
                  children: [
                    if (cubit.user != null && cubit.user?.profile?.value == 'P')
                      TypeAheadField<Seller>(
                        controller: cubit.sellerController,
                        debounceDuration: const Duration(milliseconds: 10),
                        errorBuilder: (context, error) {
                          return ListTile(
                            title: Text(
                              error.toString(),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          );
                        },
                        itemBuilder: (context, option) {
                          return Listener(
                            onPointerDown: (_) {},
                            child: ListTile(
                              title: Text(option.name.toString()),
                            ),
                          );
                        },
                        onSelected: (option) {
                          cubit.setSelectedSeller(option);
                        },
                        suggestionsCallback: (value) async {
                          final sellers =
                              await cubit.searchSellers(query: value);

                          return sellers;
                        },
                        emptyBuilder: (context) {
                          return ListTile(
                            title: Text(
                              'Nenhum resultado encontrado',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          );
                        },
                        builder: (context, controller, focusNode) {
                          return SoLabeledField(
                            label: 'Vendedor',
                            child: TextFormField(
                              controller: controller,
                              focusNode: focusNode,
                              style: soFieldTextStyle,
                              cursorColor: SoColor.primary,
                              minLines: 1,
                              maxLines: 1,
                              decoration: soFieldDecoration(
                                hint: 'Escolha o vendedor',
                              ),
                            ),
                          );
                        },
                      ),
                    if (cubit.personType == PersonType.physical)
                      SwitchListTile(
                        contentPadding: const EdgeInsets.all(0),
                        title: const Text('É Produtor Rural?'),
                        value: (cubit.isRuralProducer ?? false),
                        onChanged: (value) {
                          cubit.setCustomerIsRuralProducer(value);
                        },
                        activeThumbColor: SoColor.onPrimary,
                        activeTrackColor: SoColor.primary,
                        inactiveThumbColor: SoColor.card,
                        inactiveTrackColor: SoColor.neutral300,
                        trackOutlineColor:
                            WidgetStateProperty.all(Colors.transparent),
                      ),
                    if (cubit.personType == PersonType.legal)
                      SwitchListTile(
                        contentPadding: const EdgeInsets.all(0),
                        title: const Text('É órgão público?'),
                        value: (cubit.isPublicAgency ?? false),
                        onChanged: (value) {
                          cubit.setCustomerIsPublicAgency(value);
                        },
                        activeThumbColor: SoColor.onPrimary,
                        activeTrackColor: SoColor.primary,
                        inactiveThumbColor: SoColor.card,
                        inactiveTrackColor: SoColor.neutral300,
                        trackOutlineColor:
                            WidgetStateProperty.all(Colors.transparent),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
