import 'package:flutter/material.dart';

class StatusPaymentPage extends StatelessWidget {
  const StatusPaymentPage({
    super.key,
    required this.orderId,
    required this.customerName,
    required this.storeName,
    this.autoRequestStatus = true,
    required this.onPaymentPaid,
    required this.onPaymentFailed,
    required this.onAccessPagePayment,
    required this.onDownloadRequest,
    this.isLoadingDownload = false,
  });

  final int orderId;
  final String customerName;
  final String storeName;
  final bool autoRequestStatus;
  final void Function(bool isPaid) onPaymentPaid;
  final VoidCallback onPaymentFailed;
  final void Function(String url) onAccessPagePayment;
  final Future<void> Function(String urlDownload) onDownloadRequest;
  final bool isLoadingDownload;

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Status pagamento (stub local)'));
  }
}
