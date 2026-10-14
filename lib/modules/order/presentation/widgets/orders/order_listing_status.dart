// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_listing.dart';

class OrderListingStatus extends StatelessWidget {
  final OrderListing order;

  const OrderListingStatus({
    super.key,
    required this.order,
  });

  @override
  Widget build(BuildContext context) {
    return SelectionArea(
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: 'Status: ',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                  ),
            ),
            TextSpan(
              text: Helpers.getOrderListingStatusMessage(order),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Helpers.mapOrderListingStatusToColor(order),
                  // fontSize: 16,
                  fontWeight: FontWeight.w600),
            )
          ],
        ),
      ),
    );
  }
}
