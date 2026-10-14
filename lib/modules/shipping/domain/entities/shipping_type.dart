// Project imports:
import 'package:app_jspecas/modules/order/domain/entities/order_base_option.dart';

class ShippingType extends OrderBaseOption {
  const ShippingType({
    final String? name,
    final String? value,
  }) : super(
          name: name,
          value: value,
        );

  @override
  String toString() {
    return 'ShippingType(name: $name, value: $value, hashCode: $hashCode)';
  }
}
