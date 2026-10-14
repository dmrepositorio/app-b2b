// Project imports:
import 'package:app_jspecas/modules/company/domain/entities/company.dart';
import 'package:flutter/foundation.dart';

class CompanyModel extends Company {
  const CompanyModel({
    required final num id,
    required final String fantasyName,
    required final String corporateName,
    required final num pricingTableId,
    required final String document,
    final String? cepAddress,
  }) : super(
          id: id,
          fantasyName: fantasyName,
          corporateName: corporateName,
          pricingTableId: pricingTableId,
          document: document,
          cepAddress: cepAddress,
        );

  factory CompanyModel.fromJson({required Map<String, dynamic> json}) {
    return CompanyModel(
      id: num.parse(json['codemp'].toString()),
      fantasyName: json['nomefantasia'],
      corporateName: json['razaosocial'],
      pricingTableId: num.tryParse(json['codtabcalc'].toString()) ??
          ((kDebugMode) ? 2001 : json['codtabcalc']),
      document: json['cgc'],
      cepAddress: json['endereco'],
    );
  }

  factory CompanyModel.fromEntity({required Company company}) {
    return CompanyModel(
      id: company.id,
      fantasyName: company.fantasyName,
      corporateName: company.corporateName,
      pricingTableId: company.pricingTableId,
      document: company.document,
      cepAddress: company.cepAddress,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'codemp': id,
      'nomefantasia': fantasyName,
      'razaosocial': corporateName,
      'codtabcalc': pricingTableId,
      'cgc': document,
    };
  }
}
