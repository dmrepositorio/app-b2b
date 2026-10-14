import 'package:app_jspecas/core/ui/social_ui.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:jslabs_theme/widgets/dialog/base_modal_dialog.dart';
import 'package:lottie/lottie.dart';

class AccountExclusionForm extends StatefulWidget {
  const AccountExclusionForm({super.key});

  @override
  State<AccountExclusionForm> createState() => _AccountExclusionFormState();

  static void show(BuildContext context) {
    if (MaterialTheme.isCompactScreen(context)) {
      return;
    }

    showDialog(
      context: context,
      builder: (context) => const BaseModalDialog(
        maxWidth: 600,
        child: AccountExclusionForm(),
      ),
    );
  }
}

class _AccountExclusionFormState extends State<AccountExclusionForm> {
  bool _isConfirmed = false;
  bool _isProcessing = false;
  bool _isProcessed = false;

  void _toggleConfirmation() {
    setState(() {
      _isConfirmed = !_isConfirmed;
    });
  }

  Future<void> _submit() async {
    if (_isConfirmed) {
      setState(() {
        _isProcessing = true;
      });
      await Future.delayed(const Duration(seconds: 2));
      setState(() {
        _isProcessed = true;
        _isProcessing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(22.0),
      child: AnimatedCrossFade(
        duration: const Duration(milliseconds: 300),
        crossFadeState:
            _isProcessed ? CrossFadeState.showSecond : CrossFadeState.showFirst,
        firstChild: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SelectableText(
              'Solicitar exclusão de conta',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const Gap(16),
            SelectableText.rich(
              TextSpan(
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                children: [
                  TextSpan(children: [
                    TextSpan(
                      text: 'Aviso: ',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    TextSpan(
                      text:
                          'Ao excluir sua conta, você perderá o acesso ao seu cadastro, histórico de compras e pedidos, sem possibilidade de recuperação dessas informações. Todos os dados serão eliminados de forma permanente. Para realizar compras em nosso site no futuro, será necessário criar um novo cadastro.\n\n',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                    ),
                  ]),
                  TextSpan(
                    children: [
                      const TextSpan(
                        text:
                            'O prazo para processar sua solicitação pode ser de até ',
                      ),
                      TextSpan(
                          text: '20 dias.\n\n',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              )),
                    ],
                  ),
                  const TextSpan(
                    text:
                        'Você tem o direito de excluir a sua conta. Manteremos em nossos sistemas apenas os dados pessoais necessários para que possamos cumprir com uma obrigação legal para tanto, sempre de acordo com a Lei Geral de Proteção de Dados.',
                  ),
                ],
              ),
            ),
            if (MaterialTheme.isCompactScreen(context))
              const Spacer()
            else
              const Gap(32),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _isConfirmed,
              onChanged: (_) => _toggleConfirmation(),
              title: Text(
                'Li e concordo com os termos acima',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
              ),
            ),
            const Gap(16),
            Align(
              alignment: Alignment.centerRight,
              child: SizedBox(
                width: MaterialTheme.isCompactScreen(context)
                    ? double.infinity
                    : null,
                child: SoButton(
                  label: 'Confirmar exclusão de conta',
                  loading: _isProcessing,
                  onPressed: _isConfirmed
                      ? () {
                          _submit();
                        }
                      : null,
                ),
              ),
            ),
          ],
        ),
        secondChild: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LottieBuilder.asset(
                'assets/animations/confirm_order.json',
                height: 200,
                repeat: false,
              ),
              const Gap(16),
              Text(
                'Solititação enviada com sucesso!',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
