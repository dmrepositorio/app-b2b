// Project imports:
import 'package:app_jspecas/modules/shipping/domain/entities/shipping_company.dart';

class ShippingCompanyModel extends ShippingCompany {
  const ShippingCompanyModel({
    num? id,
    String? corporateName,
    String? document,
  }) : super(
          id: id,
          corporateName: corporateName,
          document: document,
        );

  factory ShippingCompanyModel.fromJson({required Map<String, dynamic> json}) {
    return ShippingCompanyModel(
      id: num.tryParse(json['codparc'].toString()),
      corporateName: json['razaosocial'],
      document: json['cgc_cpf'],
    );
  }

  factory ShippingCompanyModel.fromEntity({required ShippingCompany entity}) {
    return ShippingCompanyModel(
      id: entity.id,
      corporateName: entity.corporateName,
      document: entity.document,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'codparc': id,
      'razaosocial': corporateName,
      'cgc_cpf': document,
    };
  }
}
