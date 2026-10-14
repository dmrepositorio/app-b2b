// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:gap/gap.dart';

// Project imports:
import 'package:app_jspecas/core/ui/social_ui.dart';

/// Texto digitado nos campos do cadastro, igual ao do login.
const soFieldTextStyle = TextStyle(fontSize: 15, color: SoColor.ink);

/// Campo no padrão do login: a dica fica dentro e o rótulo vai acima, por
/// [SoLabeledField].
InputDecoration soFieldDecoration({
  String? hint,
  Widget? prefix,
  Widget? suffix,
  BoxConstraints? suffixConstraints,
}) =>
    soLoginInputDecoration(hint: hint).copyWith(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      hintStyle: const TextStyle(fontSize: 15, color: SoColor.neutral400),
      prefixIcon: prefix,
      suffixIcon: suffix,
      suffixIconConstraints: suffixConstraints,
    );

/// Rótulo acima do campo, como o `_FieldLabel` do login.
class SoLabeledField extends StatelessWidget {
  final String label;
  final Widget child;

  const SoLabeledField({super.key, required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: SoColor.ink,
          ),
        ),
        const Gap(8),
        child,
      ],
    );
  }
}

/// Título de seção dos formulários de cadastro ("Endereço").
class SoFormSectionTitle extends StatelessWidget {
  final String text;

  const SoFormSectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          letterSpacing: -.2,
          color: SoColor.ink,
        ),
      ),
    );
  }
}

/// Diálogo de confirmação no visual do kit: card branco, título forte e
/// botões pill (cancelar vazado à esquerda, confirmar laranja à direita).
class SoDialog extends StatelessWidget {
  final String title;
  final String message;
  final String confirmLabel;
  final VoidCallback onConfirm;
  final String? cancelLabel;
  final VoidCallback? onCancel;

  const SoDialog({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.onConfirm,
    this.cancelLabel,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: SoColor.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SoRadius.lg),
      ),
      titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      contentPadding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
      title: Text(
        title,
        style: const TextStyle(
          fontFamily: soFontFamily,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: SoColor.ink,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            message,
            style: const TextStyle(
              fontFamily: soFontFamily,
              fontSize: 14,
              height: 1.45,
              color: SoColor.inkSoft,
            ),
          ),
          const Gap(20),
          Row(
            children: [
              if (cancelLabel != null) ...[
                Expanded(
                  child: SoButton(
                    label: cancelLabel!,
                    variant: SoButtonVariant.outline,
                    height: 46,
                    onPressed: onCancel,
                  ),
                ),
                const Gap(12),
              ],
              Expanded(
                child: SoButton(
                  label: confirmLabel,
                  height: 46,
                  onPressed: onConfirm,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
