import 'package:app_jspecas/modules/auth/domain/access_mode_options.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:jslabs_theme/widgets/bottom_sheet/base_modal_bottom_sheet.dart';

class AccessModeSheet extends StatelessWidget {
  const AccessModeSheet({
    super.key,
    required this.options,
    this.userName,
  });

  final List<AccessModeOption> options;
  final String? userName;

  static Future<AppAccessMode?> show({
    required BuildContext context,
    required List<AccessModeOption> options,
    String? userName,
  }) {
    return showModalBottomSheet<AppAccessMode>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      isDismissible: false,
      enableDrag: false,
      builder: (context) => AccessModeSheet(
        options: options,
        userName: userName,
      ),
    );
  }

  IconData _iconFor(AppAccessMode mode) => switch (mode) {
        AppAccessMode.vendedor => Icons.storefront_outlined,
        AppAccessMode.gestor => Icons.insights_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final greeting = userName?.trim();
    final subtitle = greeting != null && greeting.isNotEmpty
        ? 'Olá, $greeting. Como deseja acessar?'
        : 'Como deseja acessar o app?';

    return BaseModalBottomSheet(
      title: 'Tipo de acesso',
      subtitle: subtitle,
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: options.length,
        separatorBuilder: (_, __) => const Gap(12),
        itemBuilder: (context, index) {
          final option = options[index];
          return Material(
            color: MaterialTheme.offWhite,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => Navigator.of(context).pop(option.mode),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: MaterialTheme.brandOrange.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Icon(
                          _iconFor(option.mode),
                          color: MaterialTheme.brandOrange,
                          size: 26,
                        ),
                      ),
                    ),
                    const Gap(16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            option.title,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: MaterialTheme.ink,
                                ),
                          ),
                          const Gap(4),
                          Text(
                            option.description,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: MaterialTheme.neutral600),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: MaterialTheme.neutral600,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
