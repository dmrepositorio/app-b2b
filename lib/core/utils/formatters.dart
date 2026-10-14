// Flutter imports:
import 'dart:developer';

import 'package:flutter/services.dart';

class RangeTextInputFormatter extends TextInputFormatter {
  final double capValue;
  bool isPercentage = false;

  RangeTextInputFormatter.percentage({
    this.capValue = 100.0,
    this.isPercentage = true,
  });

  RangeTextInputFormatter({
    required this.capValue,
  });

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final int selectionIndexFromTheRight =
        newValue.text.length - newValue.selection.end;
    late final String newString;
    if (isPercentage) {
      newString = newValue.text
          // Step 1: Replace all commas with dots
          .replaceAll(',', '.')
          // Step 2: Use a regular expression to keep only two digits after the dot
          .replaceAllMapped(
              RegExp(r'(\.\d{2})\d+'), (Match m) => m.group(1) ?? '');
    } else {
      newString =
          newValue.text.replaceAll(RegExp('[^0-9,]'), '').replaceAll(',', '.');
    }

    log('newString: $newString');

    if (newString.isEmpty) {
      return newValue;
    }

    log('newString: $newString');
    final double doubleValue = double.parse(newString.replaceAll(',', '.'));

    if (doubleValue > capValue) {
      String cappedValueString;

      // Adjusted to allow two decimal places for percentages as well
      cappedValueString = capValue.toStringAsFixed(isPercentage ? 2 : 2);

      log('cappedValueString: $cappedValueString');
      return TextEditingValue(
        text: cappedValueString.replaceAll('.', ','),
        selection: TextSelection.collapsed(
          offset: cappedValueString.length - selectionIndexFromTheRight,
        ),
      );
    } else {
      return newValue;
    }
  }
}
