// Flutter imports:
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// Project imports:

enum ProductDimensionType {
  height,
  width,
  thickness,
  grossWeight,
  netWeight,
  packageQuantity;
}

extension ProductDimensionTypeExtension on ProductDimensionType {
  String get label {
    switch (this) {
      case ProductDimensionType.height:
        return 'Altura';
      case ProductDimensionType.width:
        return 'Largura';
      case ProductDimensionType.thickness:
        return 'Espessura';
      case ProductDimensionType.grossWeight:
        return 'Peso Bruto';
      case ProductDimensionType.netWeight:
        return 'Peso Líquido';
      case ProductDimensionType.packageQuantity:
        return 'Embalagem';
    }
  }

  IconData get icon {
    switch (this) {
      case ProductDimensionType.height:
        return Icons.height;
      case ProductDimensionType.width:
        return kIsWeb ? Icons.web_asset : Icons.aspect_ratio;
      case ProductDimensionType.thickness:
        return Icons.line_weight;
      case ProductDimensionType.grossWeight:
        return Icons.fitness_center;
      case ProductDimensionType.netWeight:
        return Icons.fitness_center;
      case ProductDimensionType.packageQuantity:
        return Icons.view_agenda_outlined;
    }
  }
}

class ProductDimensionCard extends StatelessWidget {
  final ProductDimensionType dimensionType;
  final String value;

  const ProductDimensionCard({
    super.key,
    required this.dimensionType,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Chip(
      side: BorderSide(
        color: Theme.of(context).colorScheme.outline,
        width: 1,
      ),
      avatar: Icon(
        dimensionType.icon,
        size: 18,
      ),
      label: SelectableText(
        '${dimensionType.label}: $value',
      ),
    );
  }
}
