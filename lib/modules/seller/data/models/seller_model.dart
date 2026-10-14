import 'package:app_jspecas/modules/seller/domain/entities/seller.dart';

class SellerModel extends Seller {
  const SellerModel({
    required super.id,
    required super.name,
    required super.companyId,
    required super.active,
    super.customerId,
    super.regionId,
    super.functionId,
    super.email,
  });

  factory SellerModel.fromJson({required Map<String, dynamic> json}) {
    return SellerModel(
      id: json['codvend'],
      name: json['apelido'],
      companyId: json['codemp'],
      active: json['ativo'],
      customerId: json['codparc'],
      regionId: json['codreg'],
      functionId: json['codfunc'],
      email: json['email'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'codvend': super.id,
      'apelido': super.name,
      'codemp': super.companyId,
      'ativo': super.active,
      'codparc': super.customerId,
      'codreg': super.regionId,
      'codfunc': super.functionId,
      'email': super.email,
    };
  }
}
