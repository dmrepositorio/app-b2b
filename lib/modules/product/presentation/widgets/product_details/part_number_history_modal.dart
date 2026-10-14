// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:

import 'package:jslabs_theme/widgets/primitives/base_list_tile_text_info.dart';
import 'package:app_jspecas/modules/product/domain/entities/part_number_history.dart';
import 'package:jslabs_theme/widgets/bottom_sheet/base_modal_bottom_sheet.dart';

class PartNumberHistoryModal extends StatefulWidget {
  final List<PartNumberHistory> partNumberHistory;

  const PartNumberHistoryModal({
    super.key,
    required this.partNumberHistory,
  });

  @override
  State<PartNumberHistoryModal> createState() => _PartNumberHistoryModalState();

  static Future<void> show(
    BuildContext context, {
    required List<PartNumberHistory> partNumberHistory,
  }) async {
    await showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => PartNumberHistoryModal(
        partNumberHistory: partNumberHistory,
      ),
    );
  }
}

class _PartNumberHistoryModalState extends State<PartNumberHistoryModal> {
  List<PartNumberHistory> get partNumberHistory => widget.partNumberHistory;

  @override
  Widget build(BuildContext context) {
    return BaseModalBottomSheet(
      icon: Icons.history_outlined,
      title: 'Histórico Part Number',
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.5,
        child: ListView.separated(
          itemCount: partNumberHistory.length,
          itemBuilder: (context, index) {
            final item = partNumberHistory[index];
            return BaseListTileTextInfo(
              field: item.manufacturer,
              value: item.partNumber,
              horizontal: true,
            );
          },
          separatorBuilder: (context, index) => Divider(
            color: Theme.of(context).colorScheme.outline,
          ),
        ),
      ),
    );
  }
}
