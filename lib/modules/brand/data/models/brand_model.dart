// Dart imports:

// Project imports:
import 'package:app_jspecas/modules/brand/domain/entities/brand.dart';

class BrandModel extends Brand {
  const BrandModel({
    final num? id,
    final String? description,
    final num? idProducer,
    final bool? isActive,
  }) : super(
          id: id,
          description: description,
          idProducer: idProducer,
          isActive: isActive,
        );

  factory BrandModel.fromJson({required Map<String, dynamic> json}) {
    final bool isActive = json['ad_ativo'] == 'S' ? true : false;

    return BrandModel(
      id: num.tryParse(json['codmarca'].toString()),
      description: json['descricao'],
      idProducer: num.tryParse(json['ad_codfabricante'].toString()),
      isActive: isActive,
    );
  }

  factory BrandModel.fromEntity({required Brand brand}) {
    return BrandModel(
      id: brand.id,
      description: brand.description,
      idProducer: brand.idProducer,
      isActive: brand.isActive,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'codmarca': id,
      'descricao': description,
      'ad_codfabricante': idProducer,
      'ad_ativo': isActive ?? false ? 'S' : 'N',
    };
  }
}
