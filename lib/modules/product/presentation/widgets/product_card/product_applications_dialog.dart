import 'package:jslabs_theme/widgets/dialog/base_modal_dialog.dart';
import 'package:jslabs_theme/widgets/primitives/base_card.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:flutter/material.dart';
import 'package:jslabs_theme/widgets/bottom_sheet/base_modal_bottom_sheet.dart';

class ProductApplicationsDialog extends StatefulWidget {
  const ProductApplicationsDialog({super.key, required this.application});
  final String application;

  @override
  State<ProductApplicationsDialog> createState() =>
      _ProductApplicationsDialogState();

  static Future<void> show(BuildContext context,
      {required String application}) async {
    if (MaterialTheme.getScreenSize(context) == ScreenSize.compact) {
      return await showModalBottomSheet(
        context: context,
        showDragHandle: true,
        useRootNavigator: true,
        builder: (context) {
          return ProductApplicationsDialog(
            application: application,
          );
        },
      );
    }
    return await showDialog(
      context: context,
      builder: (context) {
        return ProductApplicationsDialog(
          application: application,
        );
      },
    );
  }
}

class _ProductApplicationsDialogState extends State<ProductApplicationsDialog> {
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (MaterialTheme.getScreenSize(context) != ScreenSize.compact) {
          return BaseModalDialog(
            icon: Icons.info_outline_rounded,
            maxWidth: MediaQuery.sizeOf(context).width * 0.2,
            title: 'Aplicações',
            child: BaseCard(
              child: SelectableText(
                widget.application,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          );
        } else {
          return BaseModalBottomSheet(
            icon: Icons.info_outline_rounded,
            title: 'Aplicações',
            child: BaseCard(
              child: SelectableText(
                widget.application,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          );
        }
      },
    );
  }
}
