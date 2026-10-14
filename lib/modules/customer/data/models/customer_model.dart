// Project imports:
import 'package:app_jspecas/modules/customer/data/models/customer_address_model.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer.dart';

class CustomerModel extends Customer {
  const CustomerModel({
    required num id,
    required String name,
    required String? document,
    required bool isCustomer,
    required bool active,
    num? pricingTableId,
    bool? isSupplier,
    String? personType,
    String? icmsClassification,
    String? email,
    String? phone,
    num? regionId,
    num? sellerId,
    String? corporateName,
    bool? isRuralProducer,
    bool? isPublicAgency,
    CustomerAddressModel? address,
  }) : super(
          id: id,
          name: name,
          document: document,
          isCustomer: isCustomer,
          active: active,
          pricingTableId: pricingTableId,
          isSupplier: isSupplier,
          personType: personType,
          icmsClassification: icmsClassification,
          email: email,
          phone: phone,
          regionId: regionId,
          sellerId: sellerId,
          corporateName: corporateName,
          isRuralProducer: isRuralProducer,
          isPublicAgency: isPublicAgency,
          address: address,
        );

  factory CustomerModel.fromJson({required Map<String, dynamic> json}) {
    return CustomerModel(
      id: num.parse(json['codparc'].toString()),
      name: json['nomeparc'],
      document: json['cgc_cpf'],
      isCustomer: json['cliente'],
      active: json['ativo'],
      isSupplier: json['fornecedor'],
      personType: json['tippessoa'],
      icmsClassification: json['classificms'],
      email: json['email'],
      phone: json['telefone'],
      pricingTableId: num.tryParse(json['codtab'].toString()),
      regionId: num.tryParse(json['codreg'].toString()),
      sellerId: num.tryParse(json['codvend'].toString()),
      corporateName: json['razaosocial'],
      isRuralProducer: json['ad_produdorrural'] ?? false,
      isPublicAgency: json['ad_orgaopublico'] ?? false,
      address: json['endereco'] != null
          ? CustomerAddressModel.fromJson(json: json['endereco'])
          : null,
    );
  }

  CustomerModel copyWith({
    num? id,
    String? name,
    String? document,
    bool? isCustomer,
    bool? active,
    num? pricingTableId,
    bool? isSupplier,
    String? personType,
    String? icmsClassification,
    String? email,
    String? phone,
    num? regionId,
    num? sellerId,
    String? corporateName,
    bool? isRuralProducer,
    bool? isPublicAgency,
    CustomerAddressModel? address,
  }) {
    return CustomerModel(
      id: id ?? this.id,
      name: name ?? this.name,
      document: document ?? this.document,
      isCustomer: isCustomer ?? this.isCustomer,
      active: active ?? this.active,
      pricingTableId: pricingTableId ?? this.pricingTableId,
      isSupplier: isSupplier ?? this.isSupplier,
      personType: personType ?? this.personType,
      icmsClassification: icmsClassification ?? this.icmsClassification,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      regionId: regionId ?? this.regionId,
      sellerId: sellerId ?? this.sellerId,
      corporateName: corporateName ?? this.corporateName,
      isRuralProducer: isRuralProducer ?? this.isRuralProducer,
      isPublicAgency: isPublicAgency ?? this.isPublicAgency,
      address: address ??
          (this.address != null
              ? CustomerAddressModel.fromEntity(
                  customerAddress: this.address!,
                )
              : null),
    );
  }

  factory CustomerModel.fromEntity({required Customer customer}) {
    return CustomerModel(
      id: customer.id,
      name: customer.name,
      document: customer.document,
      isCustomer: customer.isCustomer,
      active: customer.active,
      isSupplier: customer.isSupplier,
      personType: customer.personType,
      icmsClassification: customer.icmsClassification,
      email: customer.email,
      phone: customer.phone,
      pricingTableId: customer.pricingTableId,
      regionId: customer.regionId,
      sellerId: customer.sellerId,
      corporateName: customer.corporateName,
      isRuralProducer: customer.isRuralProducer,
      isPublicAgency: customer.isPublicAgency,
      address: customer.address != null
          ? CustomerAddressModel.fromEntity(customerAddress: customer.address!)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'codparc': id,
      'nomeparc': name,
      'cgc_cpf': document,
      'cliente': isCustomer,
      'ativo': active,
      'fornecedor': isSupplier,
      'tippessoa': personType,
      'classificms': icmsClassification,
      'email': email,
      'telefone': phone,
      'codtab': pricingTableId,
      'codreg': regionId,
      'codvend': sellerId,
      'razaosocial': corporateName,
      'ad_produdorrural': isRuralProducer,
      'ad_orgaopublico': isPublicAgency,
      'endereco': address != null
          ? CustomerAddressModel.fromEntity(customerAddress: address!).toJson()
          : null,
    };
  }
}
