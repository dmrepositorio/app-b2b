import 'package:checkout/module/safelink/data/models/address_model.dart';
import 'package:checkout/module/safelink/data/models/customer_model.dart';
import 'package:checkout/module/safelink/data/models/item_order_model.dart';

class PaymentSafeLinkEntryModel {
  PaymentSafeLinkEntryModel({
    required this.orderId,
    required this.totalValue,
    required this.storeCnpj,
    required this.shippingValue,
    required this.idStore,
    required this.customer,
    required this.address,
    required this.items,
  });

  final String orderId;
  final double totalValue;
  final String storeCnpj;
  final double shippingValue;
  final int idStore;
  final CustomerModel customer;
  final AddressModel address;
  final List<ItemModel> items;
}
