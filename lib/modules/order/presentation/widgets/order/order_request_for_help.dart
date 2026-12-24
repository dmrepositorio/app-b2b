import 'dart:async';
import 'package:app_jspecas/core/config/marca.dart';
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/messenger/domain/entities/messenge_send.dart';
import 'package:app_jspecas/core/messenger/domain/entities/parameter_messenge.dart';
import 'package:app_jspecas/core/messenger/domain/usecases/send_messenge.dart';

import 'package:jslabs_theme/widgets/dialog/base_modal_dialog.dart';
import 'package:jslabs_theme/widgets/primitives/base_button.dart';
import 'package:jslabs_theme/widgets/primitives/base_text_form_field.dart';
import 'package:jslabs_theme/widgets/primitives/modals/alerts/custom_bar.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/customer/data/models/customer_model.dart';
import 'package:app_jspecas/modules/customer/presentation/bloc/customer_creator/customer_creator_cubit.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/order/domain/entities/order.dart';

import 'package:brasil_fields/brasil_fields.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:flash/flash_helper.dart';
import 'package:jslabs_theme/widgets/bottom_sheet/base_modal_bottom_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:universal_html/html.dart' as html;

class OrderRequestForHelpWidget extends StatelessWidget {
  final Order? order;
  const OrderRequestForHelpWidget({
    super.key,
    required this.order,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: Theme.of(context).colorScheme.outline,
              ),
              padding: const EdgeInsets.all(10),
              child: Text(
                'Preciso de ajuda',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.secondaryContainer,
                      fontSize: MaterialTheme.getScreenSize(context) !=
                              ScreenSize.compact
                          ? 16
                          : 11,
                    ),
              ),
            ),
            const SizedBox(width: 8),
            FloatingActionButton(
              onPressed: () => callOnlyModalHelp(
                context,
                order: order,
              ),
              tooltip: 'Preciso de ajuda',
              shape: const CircleBorder(),
              child: SvgPicture.asset(
                'assets/images/whatsapp.svg',
                theme: SvgTheme(
                  currentColor: Theme.of(context).colorScheme.surface,
                ),
                height: 35,
                width: 35,
              ),
            ),
          ],
        ),
        if (MaterialTheme.getScreenSize(context) == ScreenSize.compact)
          const Gap(95)
      ],
    );
  }

  static void callOnlyModalHelp(
    BuildContext context, {
    required Order? order,
  }) {
    final menuCubit = getIt<MenuCubit>();

    if (MaterialTheme.getScreenSize(context) != ScreenSize.compact) {
      context.showModalFlash(
        useRootNavigator: true,
        builder: (context, controller) {
          return BaseModalDialog(
            closeButton: true,
            subtitle: _SubTitleOrderNumber(order: order),
            svgIcon: SvgPicture.asset(
              'assets/images/whatsapp.svg',
              height: 25,
              width: 25,
              theme:
                  SvgTheme(currentColor: Theme.of(context).colorScheme.primary),
            ),
            title: 'Como devo lhe ajudar?',
            maxWidth: 400,
            child: SizedBox(
              height: 500,
              child: DefaultTabController(
                length: 2,
                child: Column(
                  children: [
                    TabBar(
                        labelPadding: const EdgeInsets.all(10),
                        dividerColor: Colors.transparent,
                        indicatorSize: TabBarIndicatorSize.tab,
                        labelColor: Theme.of(context).colorScheme.primary,
                        unselectedLabelColor:
                            Theme.of(context).colorScheme.secondaryContainer,
                        tabs: [
                          Text(
                            'Deixa que a gente te chama',
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(
                                  fontSize: 15,
                                ),
                          ),
                          Text(
                            'Entrar em contato',
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(
                                  fontSize: 15,
                                ),
                          )
                        ]),
                    Expanded(
                      child: TabBarView(
                        children: [
                          _FirstTabHelp(
                            order: order,
                            menuCubit: menuCubit,
                          ),
                          _SecondTabHelp(
                            order: order,
                            menuCubit: menuCubit,
                          )
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    } else {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.90,
        ),
        showDragHandle: true,
        builder: (context) {
          return BaseModalBottomSheet(
            svgIcon: SvgPicture.asset(
              'assets/images/whatsapp.svg',
              height: 25,
              width: 25,
              theme:
                  SvgTheme(currentColor: Theme.of(context).colorScheme.primary),
            ),
            subtitleWidget: _SubTitleOrderNumber(
              order: order,
            ),
            title: 'Como devo lhe ajudar?',
            isLoading: false,
            closeButton: true,
            topPadding: true,
            child: DefaultTabController(
              length: 2,
              child: SizedBox(
                height: 500,
                child: Column(
                  children: [
                    TabBar(
                        labelPadding: const EdgeInsets.all(10),
                        dividerColor: Colors.transparent,
                        indicatorSize: TabBarIndicatorSize.tab,
                        labelColor: Theme.of(context).colorScheme.primary,
                        unselectedLabelColor:
                            Theme.of(context).colorScheme.secondaryContainer,
                        tabs: [
                          Text(
                            'Deixa que a gente te chama',
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(
                                  fontSize: 15,
                                ),
                          ),
                          Text(
                            'Entrar em contato',
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(
                                  fontSize: 15,
                                ),
                          )
                        ]),
                    Expanded(
                      child: TabBarView(
                        children: [
                          _FirstTabHelp(
                            order: order,
                            menuCubit: menuCubit,
                          ),
                          _SecondTabHelp(
                            order: order,
                            menuCubit: menuCubit,
                          )
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    }
  }
}

class _FirstTabHelp extends StatefulWidget {
  final Order? order;
  final MenuCubit menuCubit;
  // ignore: prefer_const_constructors_in_immutables
  _FirstTabHelp({
    required this.order,
    required this.menuCubit,
  });

  @override
  State<_FirstTabHelp> createState() => _FirstTabHelpState();
}

class _FirstTabHelpState extends State<_FirstTabHelp> {
  late final TextEditingController phoneNumberController;
  late SharedPreferences _prefs;

  late Timer _timer;
  int _start = 0;
  bool _loading = false;

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _prefs = await SharedPreferences.getInstance();

      _verifySendRecentHelp();
    });

    if (widget.menuCubit.user?.customer?.phone != null &&
        widget.menuCubit.user!.customer!.phone!.isNotEmpty) {
      if ((widget.menuCubit.user?.customer?.phone?.length ?? 0) == 10 ||
          (widget.menuCubit.user?.customer?.phone?.length ?? 0) == 11) {
        phoneNumberController = TextEditingController(
          text: UtilBrasilFields.obterTelefone(
              widget.menuCubit.user?.customer?.phone ?? ''),
        );
      }

      if ((widget.menuCubit.user?.customer?.phone?.length ?? 0) > 11) {
        phoneNumberController = TextEditingController(
          text: UtilBrasilFields.obterTelefone(
              widget.menuCubit.user?.customer?.phone ?? ''.substring(0, 11)),
        );
      }

      if ((widget.menuCubit.user?.customer?.phone?.length ?? 0) < 10) {
        phoneNumberController = TextEditingController(
          text: widget.menuCubit.user!.customer!.phone,
        );
      }
    } else {
      phoneNumberController = TextEditingController(text: '');
    }

    super.initState();
  }

  @override
  void dispose() {
    phoneNumberController.dispose();
    _timer = Timer(const Duration(milliseconds: 1), () {});
    _timer.cancel();

    super.dispose();
  }

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  bool finish = false;

  @override
  Widget build(BuildContext context) {
    return finish
        ? _sucessSendMessage()
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const Gap(12),
              Text(
                'Meus dados',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                    ),
              ),
              const Gap(12),
              BaseTextFormField(
                labelText: 'Nome',
                readOnly: true,
                maxLines: 1,
                enabled: false,
                decoration: BaseTextFormFieldDecorationType.outlined,
                initialValue: widget.menuCubit.user?.fullName,
              ),
              const Gap(4),
              BaseTextFormField(
                labelText: 'CNPJ',
                readOnly: true,
                decoration: BaseTextFormFieldDecorationType.outlined,
                maxLines: 1,
                enabled: false,
                inputFormatters: [CnpjInputFormatter()],
                initialValue: widget.menuCubit.user?.customer?.document != null
                    ? UtilBrasilFields.obterCnpj(
                        widget.menuCubit.user?.customer?.document ?? '',
                      )
                    : '',
              ),
              const Gap(12),
              Column(
                children: [
                  const Gap(28),
                  Text(
                    'Informe Whatsapp para contato',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w500,
                          fontSize: 16,
                        ),
                  ),
                ],
              ),
              const Gap(12),
              FormField(
                builder: (state) {
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              '+',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyLarge
                                  ?.copyWith(
                                    fontSize: 24,
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                  ),
                            ),
                          ),
                          SizedBox(
                            width: 44,
                            child: TextFormField(
                              maxLength: 2,
                              initialValue: '55',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color:
                                        Theme.of(context).colorScheme.surface,
                                  ),
                              readOnly: true,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                    RegExp(r'[0-9]')),
                              ],
                              textInputAction: TextInputAction.next,
                              onChanged: (value) {},
                              onFieldSubmitted: (value) {},
                              decoration: InputDecoration(
                                filled: true,
                                fillColor:
                                    Theme.of(context).colorScheme.primary,
                                enabledBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                  ),
                                ),
                                counterText: '',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Gap(8),
                      Flexible(
                        child: SizedBox(
                          width: 210,
                          child: Form(
                            key: formKey,
                            child: TextFormField(
                              maxLength: 16,
                              controller: phoneNumberController,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                  ),
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9]'),
                                ),
                                TelefoneInputFormatter(),
                              ],
                              textInputAction: TextInputAction.next,
                              onFieldSubmitted: (value) {},
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Campo obrigatório';
                                }

                                final sanitizedValue =
                                    value.replaceAll(RegExp(r'\D'), '');

                                if (sanitizedValue.length < 10) {
                                  return 'Telefone inválido';
                                }

                                return null;
                              },
                              decoration: InputDecoration(
                                hintText: 'Informe o telefone',
                                hintStyle: Theme.of(context)
                                    .textTheme
                                    .labelLarge
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .secondaryContainer,
                                    ),
                                enabledBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                  ),
                                ),
                                counterText: '',
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const Expanded(child: SizedBox()),
              BaseButton(
                height: 55,
                onPressed: () {
                  _requestContactNeppo();
                },
                filled: true,
                child: _loading
                    ? FittedBox(
                        fit: BoxFit.contain,
                        child: CircularProgressIndicator(
                          color: Theme.of(context).colorScheme.surface,
                        ),
                      )
                    : Text(
                        'Confirmar',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                              color: Theme.of(context).colorScheme.onPrimary,
                            ),
                      ),
              ),
            ],
          );
  }

  void _verifySendRecentHelp() {
    final lastRequestDate = _prefs.getString('lastRequestDate');

    if (lastRequestDate != null && lastRequestDate.isNotEmpty) {
      setState(() {
        finish = !_checkTimeDifference(DateTime.parse(lastRequestDate));
      });
      if (finish) {
        _finishSendMensage();
      }
    }
  }

  void _setPrefs(String value) {
    _prefs.setString('lastRequestDate', DateTime.now().toString());
  }

  bool _checkTimeDifference(DateTime dateTimeToCompare) {
    final now = DateTime.now();

    final differenceInSeconds = now.difference(dateTimeToCompare).inSeconds;

    _start = differenceInSeconds > 60 ? 60 : (60 - differenceInSeconds);

    return differenceInSeconds > 60;
  }

  void _finishSendMensage() {
    setState(() {
      finish = true;
    });
    _startTimer();
  }

  void _startTimer() {
    const oneSec = Duration(seconds: 1);
    _timer = Timer.periodic(
      oneSec,
      (Timer timer) {
        if (_start == 0) {
          setState(() {
            timer.cancel();
            finish = false;
          });
        } else {
          setState(() {
            _start--;
          });
        }
      },
    );
  }

  Widget _sucessSendMessage() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Center(
              child: Icon(
                size: 80,
                color: Theme.of(context).colorScheme.primary,
                Icons.check_circle_rounded,
              ),
            ),
            const Gap(30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Text(
                'Pronto, agora é só verificar o seu Whatsapp que já entramos em contato!',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                    ),
              ),
            ),
          ],
        ),
        Positioned(
          bottom: 10,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: 'Aguarde ',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .secondaryContainer,
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                          ),
                    ),
                    TextSpan(
                      text: '$_start ',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                          ),
                    ),
                    TextSpan(
                      text: 'para solicitar um novo suporte.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .secondaryContainer,
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _loadingProgress() {
    setState(() {
      _loading = !_loading;
    });
  }

  _requestContactNeppo() async {
    _loadingProgress();
    if (formKey.currentState!.validate()) {
      const nameSpace = '25188272_a505_4db3_bcbd_0be576609442';
      const elementName = 'solicacao_ajuda_appjs';
      final sendMessenge = getIt<SendMessenge>();

      final List<ParameterMessenge> paramsMessenge = [];

      _updatePhoneCustomer();

      paramsMessenge.addAll([
        ParameterMessenge(
          type: 'text',
          text: widget.menuCubit.user?.fullName ?? '',
        ),
        ParameterMessenge(
          type: 'text',
          text: Helpers.isOrder(widget.order?.orderHeader.operation?.id)
              ? 'Pedido: '
              : 'Orçamento: ',
        ),
        ParameterMessenge(
          type: 'text',
          text: (widget.order?.orderHeader.id ?? '').toString(),
        ),
        ParameterMessenge(
          type: 'text',
          text: 'R\$ ${widget.order?.totalPrice ?? 0.0}',
        ),
      ]);

      MessengeSending messengeSending;

      messengeSending = MessengeSending(
        phone: '+55${phoneNumberController.text.replaceAll(' ', '')}',
        namespace: nameSpace,
        elementName: elementName,
        message: "Solicitacão de ajuda",
        parameters: paramsMessenge,
      );

      final send = await sendMessenge(
          SendMessengeParams(messengeSending: messengeSending));

      send.fold(
        (failure) => {
          context.showFlash<bool>(
            duration: const Duration(seconds: 10),
            builder: (context, controller) {
              return CustomBar(
                title: 'Ocorreu um erro',
                message:
                    'Ocorreu um erro ao tentar solicitar contato, tente novamente em alguns instantes.',
                icon: Icons.warning_amber_rounded,
                controller: controller,
              );
            },
          )
        },
        (status) {
          _start = 60;
          _setPrefs(DateTime.now().toString());
          _finishSendMensage();
        },
      );
    }
    _loadingProgress();
  }

  void _updatePhoneCustomer() {
    final customerCubit = getIt<CustomerCreatorCubit>();
    final menuCubit = getIt<MenuCubit>();

    if (menuCubit.user != null && menuCubit.user?.customer != null) {
      final phone =
          UtilBrasilFields.removeCaracteres(phoneNumberController.text);
      final updateCustomer =
          CustomerModel.fromEntity(customer: menuCubit.user!.customer!)
              .copyWith(phone: phone);

      customerCubit.updateCustomer(customer: updateCustomer);
    }
  }
}

class _SecondTabHelp extends StatelessWidget {
  final Order? order;
  final MenuCubit menuCubit;

  const _SecondTabHelp({
    required this.order,
    required this.menuCubit,
  });
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        const Gap(12),
        Text(
          'Meus dados',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w500,
                fontSize: 16,
              ),
        ),
        const Gap(12),
        BaseTextFormField(
          labelText: 'Nome',
          readOnly: true,
          maxLines: 1,
          enabled: false,
          decoration: BaseTextFormFieldDecorationType.outlined,
          initialValue: menuCubit.user?.fullName,
        ),
        const Gap(4),
        BaseTextFormField(
          labelText: 'CNPJ',
          readOnly: true,
          decoration: BaseTextFormFieldDecorationType.outlined,
          maxLines: 1,
          enabled: false,
          initialValue: UtilBrasilFields.obterCnpj(
            menuCubit.user?.customer?.document ?? '',
          ),
        ),
        const Expanded(child: SizedBox()),
        BaseButton(
          onPressed: () async => await contactJsHelpWhatsapp(),
          filled: true,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(
                'assets/images/whatsapp.svg',
                theme: SvgTheme(
                  currentColor: Theme.of(context).colorScheme.surface,
                ),
                height: 26,
                width: 26,
              ),
              const Gap(12),
              Text(
                'Continuar no Whatsapp',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onPrimary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> contactJsHelpWhatsapp() async {
    final isOrderText = Helpers.isOrder(order?.orderHeader.operation?.id)
        ? 'Pedido: '
        : 'Orçamento: ';

    const phoneJs = Marca.whatsapp;
    final message =
        "Olá, sou o(a) ${menuCubit.user?.name ?? ''}!\n\nMeu documento é ${UtilBrasilFields.obterCnpj(
      menuCubit.user?.customer?.document ?? '',
    )} preciso de ajuda com o meu $isOrderText\n\n$isOrderText${order?.orderHeader.id}";

    final url =
        "whatsapp://send?phone=$phoneJs&text=${Uri.encodeFull(message)}";

    if (kIsWeb) {
      html.window.open(url, '_blank');
    } else {
      //TODO: platform.iOS in native apps
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        throw 'Could not launch $url';
      }
    }
  }
}

class _SubTitleOrderNumber extends StatelessWidget {
  final Order? order;
  const _SubTitleOrderNumber({
    required this.order,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: Helpers.isOrder(order?.orderHeader.operation?.id)
                    ? 'Pedido: '
                    : 'Orçamento: ',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.secondaryContainer,
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                    ),
              ),
              TextSpan(
                text: order?.orderHeader.id.toString(),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.secondaryContainer,
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
