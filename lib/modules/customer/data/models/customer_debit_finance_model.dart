import 'package:app_jspecas/modules/customer/domain/entities/customer_debit_finance.dart';

class CustomerDebitFinanceModel extends CustomerDebitFinance {
  const CustomerDebitFinanceModel({
    required super.hasDebitFinance,
  });

  factory CustomerDebitFinanceModel.fromJson(Map<String, dynamic> json) {
    return CustomerDebitFinanceModel(
      hasDebitFinance: json['inadimplente'],
    );
  }

  factory CustomerDebitFinanceModel.fromEntity(CustomerDebitFinance entity) {
    return CustomerDebitFinanceModel(
      hasDebitFinance: entity.hasDebitFinance,
    );
  }
}
