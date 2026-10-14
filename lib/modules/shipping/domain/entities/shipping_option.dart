// Project imports:
import 'package:app_jspecas/modules/order/domain/entities/order_base_option.dart';

class ShippingOption extends OrderBaseOption {
  const ShippingOption({
    String? name,
    String? value,
  }) : super(
          name: name,
          value: value,
        );

  @override
  List<Object?> get props => [
        name,
        value,
      ];
}
