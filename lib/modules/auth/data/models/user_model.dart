// Project imports

import 'package:app_jspecas/modules/auth/data/models/profile_model.dart';
import 'package:app_jspecas/modules/auth/domain/entities/user.dart';
import 'package:app_jspecas/modules/company/data/models/company_model.dart';
import 'package:app_jspecas/modules/customer/data/models/customer_model.dart';
import 'package:app_jspecas/modules/result_center/data/models/result_center_model.dart';

class UserModel extends User {
  const UserModel({
    num? id,
    String? name,
    String? fullName,
    num? sellerId,
    String? email,
    String? password,
    CompanyModel? company,
    ResultCenterModel? resultCenter,
    ProfileModel? profile,
    CustomerModel? customer,
    List<String> permissions = const [],
  }) : super(
          id: id,
          name: name,
          fullName: fullName,
          sellerId: sellerId,
          email: email,
          password: password,
          company: company,
          resultCenter: resultCenter,
          profile: profile,
          customer: customer,
          permissions: permissions,
        );

  factory UserModel.fromJson({
    required Map<String, dynamic> json,
    String? password,
  }) {
    final userDetails = json['usuario'] as Map<String, dynamic>;
    final companyDetails = json['usuario']['empresa'] as Map<String, dynamic>;
    final resultCenterDetails =
        json['usuario']['centrocusto'] as Map<String, dynamic>;
    final profile = json['usuario']['perfil'] as Map<String, dynamic>?;
    final customer = json['usuario']['customer'] as Map<String, dynamic>?;
    return UserModel(
      id: num.parse(userDetails['codusu'].toString()),
      name: userDetails['nomeusu'],
      fullName: userDetails['nomeusucplt'],
      sellerId: num.parse(userDetails['codvend'].toString()),
      email: userDetails['email'],
      company: CompanyModel.fromJson(json: companyDetails),
      resultCenter: ResultCenterModel.fromJson(json: resultCenterDetails),
      profile: profile != null ? ProfileModel.fromJson(json: profile) : null,
      customer:
          customer != null ? CustomerModel.fromJson(json: customer) : null,
      password: password,
      permissions: (userDetails['permissoes'] as List?)
              ?.map((p) => p.toString())
              .toList() ??
          const [],
    );
  }

  factory UserModel.fromEntity({required User user}) {
    return UserModel(
      id: user.id,
      name: user.name,
      fullName: user.fullName,
      sellerId: user.sellerId,
      company: user.company != null
          ? CompanyModel.fromEntity(company: user.company!)
          : null,
      resultCenter: user.resultCenter != null
          ? ResultCenterModel.fromEntity(resultCenter: user.resultCenter!)
          : null,
      profile: user.profile != null
          ? ProfileModel.fromEntity(profile: user.profile!)
          : null,
      customer: user.customer != null
          ? CustomerModel.fromEntity(customer: user.customer!)
          : null,
      email: user.email,
      permissions: user.permissions,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'usuario': {
        'codusu': id,
        'nomeusu': name,
        'nomeusucplt': fullName,
        'codvend': sellerId,
        'email': email,
        'empresa': company != null
            ? CompanyModel.fromEntity(company: company!).toJson()
            : null,
        'centrocusto': resultCenter != null
            ? ResultCenterModel.fromEntity(resultCenter: resultCenter!).toJson()
            : null,
        'perfil': profile != null
            ? ProfileModel.fromEntity(profile: profile!).toJson()
            : null,
        'password': password ?? '',
        'customer': customer != null
            ? CustomerModel.fromEntity(customer: customer!).toJson()
            : null,
        'permissoes': permissions,
      },
    };
  }

  UserModel copyWith({
    num? id,
    String? name,
    String? fullName,
    num? sellerId,
    String? email,
    CompanyModel? company,
    ResultCenterModel? resultCenter,
    String? password,
    ProfileModel? profile,
    CustomerModel? customer,
    List<String>? permissions,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      fullName: fullName ?? this.fullName,
      sellerId: sellerId ?? this.sellerId,
      email: email ?? this.email,
      company: company ??
          (this.company != null
              ? CompanyModel.fromEntity(company: this.company!)
              : null),
      resultCenter: resultCenter ??
          (this.resultCenter != null
              ? ResultCenterModel.fromEntity(resultCenter: this.resultCenter!)
              : null),
      password: password ?? this.password,
      profile: profile ??
          (this.profile != null
              ? ProfileModel.fromEntity(profile: this.profile!)
              : null),
      customer: customer ??
          (this.customer != null
              ? CustomerModel.fromEntity(customer: this.customer!)
              : null),
      permissions: permissions ?? this.permissions,
    );
  }
}
