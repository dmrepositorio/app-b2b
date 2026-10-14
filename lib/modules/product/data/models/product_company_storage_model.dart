// Project imports:
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_company_storage.dart';

class ProductCompanyStorageModel extends ProductCompanyStorage {
  const ProductCompanyStorageModel({
    required super.available,
    required super.reserved,
    required super.quantity,
    required super.updatedAt,
    required super.companyId,
    required super.companyFantasyName,
    required super.locationId,
    required super.locationDescription,
    required super.type,
    required super.authority,
  });

  factory ProductCompanyStorageModel.fromJson(
      {required Map<String, dynamic> json}) {
    return ProductCompanyStorageModel(
      locationId: json['codlocal'],
      available: json['disponivel'],
      reserved: json['reservado'],
      quantity: json['estoque'],
      updatedAt: Helpers.stringToDateTime(json['dh_alteracao'], withTime: true),
      companyId: json['codemp'],
      companyFantasyName: json['nome_empresa'],
      locationDescription: json['desc_local'],
      type: json['tipo'],
      authority: json['autoridade'],
    );
  }

  factory ProductCompanyStorageModel.fromEntity(
      {required ProductCompanyStorage entity}) {
    return ProductCompanyStorageModel(
      available: entity.available,
      reserved: entity.reserved,
      quantity: entity.quantity,
      updatedAt: entity.updatedAt,
      companyId: entity.companyId,
      companyFantasyName: entity.companyFantasyName,
      locationId: entity.locationId,
      locationDescription: entity.locationDescription,
      type: entity.type,
      authority: entity.authority,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'disponivel': available,
      'reservado': reserved,
      'estoque': quantity,
      'dh_alteracao': Helpers.dateTimeToString(updatedAt, withTime: true),
      'codemp': companyId,
      'nome_empresa': companyFantasyName,
      'codlocal': locationId,
      'desc_local': locationDescription,
      'tipo': type,
      'autoridade': authority,
    };
  }
}
