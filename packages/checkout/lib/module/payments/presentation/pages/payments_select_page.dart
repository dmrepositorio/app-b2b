import 'package:checkout/module/safelink/data/models/payment_safe_link_entry_model.dart';
import 'package:flutter/material.dart';

enum PaymentType { boleto, fixPay, creditCard, pix }

class PaymentsSelectPage extends StatelessWidget {
  const PaymentsSelectPage({
    super.key,
    required this.paymentSafeLinkEntry,
    required this.isB2b,
    required this.onSuccessCreateLink,
    required this.onFailureCreateLink,
  });

  final PaymentSafeLinkEntryModel paymentSafeLinkEntry;
  final bool isB2b;
  final void Function(PaymentType value) onSuccessCreateLink;
  final void Function(String value) onFailureCreateLink;

  static Future<bool> hasPaymentAvailable({
    required int storeId,
    String? orderId,
  }) async =>
      false;

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Pagamentos indisponíveis (stub local)'));
  }
}
