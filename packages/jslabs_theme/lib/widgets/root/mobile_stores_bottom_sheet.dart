import 'package:flutter/material.dart';
import 'package:jslabs_theme/widgets/root/mobile_stores_model.dart';

class MobileStoresBottomSheet {
  static Future<void> show(
    BuildContext context, {
    required MobileStoresModel mobileStores,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Text('App mobile: ${mobileStores.androidUrl ?? mobileStores.iosUrl ?? '-'}'),
      ),
    );
  }
}
