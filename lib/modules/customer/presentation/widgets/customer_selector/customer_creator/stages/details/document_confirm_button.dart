// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:app_jspecas/core/ui/social_ui.dart';

class DocumentConfirmButton extends StatelessWidget {
  final bool valid;
  final bool loading;
  final VoidCallback onPressed;

  const DocumentConfirmButton({
    super.key,
    this.loading = false,
    required this.valid,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    // Consulta em andamento: indicador pequeno e cinza no sufixo, sem
    // roubar a atenção do campo.
    if (loading) {
      return const Padding(
        padding: EdgeInsets.only(right: 16),
        child: SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: SoColor.muted,
          ),
        ),
      );
    }
    if (valid) {
      return IconButton(
        tooltip: 'Confirmado',
        icon: const Icon(
          Icons.check_circle_rounded,
          color: SoColor.success,
          size: 22,
        ),
        onPressed: onPressed,
      );
    }
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: SoColor.primary,
        padding: const EdgeInsets.symmetric(horizontal: 14),
      ),
      child: const Text(
        'Confirmar',
        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
    );
  }
}
