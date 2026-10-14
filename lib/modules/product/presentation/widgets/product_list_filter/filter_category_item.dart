// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/category/domain/entities/category.dart';

class FilterCategoryItem extends StatelessWidget {
  final Category category;
  final bool isChecked;
  final Function(bool?)? onChanged;

  const FilterCategoryItem({
    super.key,
    required this.category,
    required this.isChecked,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Checkbox(
          value: isChecked,
          checkColor: Theme.of(context).colorScheme.surface,
          side: BorderSide(
            color: Theme.of(context).colorScheme.primary,
            width: 2,
          ),
          fillColor: WidgetStateProperty.all(isChecked
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.surface),
          onChanged: onChanged,
          visualDensity: VisualDensity.compact,
        ),
        Text(
          category.description.toCapitalized(),
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
        ),
      ],
    );
  }
}
