// Package imports:
import 'package:intl/intl.dart';

// Project imports:
import 'package:app_jspecas/modules/customer/domain/entities/customer_lead.dart';

class CustomerLeadModel extends CustomerLead {
  const CustomerLeadModel({
    required num id,
    required num userId,
    required num customerId,
    required DateTime createdAt,
    String? socialNetwork,
    String? socialNetworkType,
    String? truckBrand,
  }) : super(
          id: id,
          userId: userId,
          customerId: customerId,
          createdAt: createdAt,
          socialNetwork: socialNetwork,
          socialNetworkType: socialNetworkType,
          truckBrand: truckBrand,
        );

  factory CustomerLeadModel.fromJson({required Map<String, dynamic> json}) {
    return CustomerLeadModel(
      id: num.parse(json['id'].toString()),
      customerId: num.parse(json['codparc'].toString()),
      userId: num.parse(json['codusu'].toString()),
      createdAt: DateFormat('dd/MM/yyyy HH:mm:ss')
          .parse(json['dtainclusao'].replaceAll('\\', '')),
      socialNetwork: json['redesocial'],
      socialNetworkType: json['tiporedesocial'],
      truckBrand: json['marcacaminhao'],
    );
  }

  factory CustomerLeadModel.fromEntity({required CustomerLead customerLead}) {
    return CustomerLeadModel(
      id: customerLead.id,
      customerId: customerLead.customerId,
      userId: customerLead.userId,
      createdAt: customerLead.createdAt,
      socialNetwork: customerLead.socialNetwork,
      socialNetworkType: customerLead.socialNetworkType,
      truckBrand: customerLead.truckBrand,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'codparc': customerId,
      'codusu': userId,
      'dtainclusao': DateFormat('dd/MM/yyyy HH:mm:ss').format(createdAt),
      'redesocial': socialNetwork,
      'tiporedesocial': socialNetworkType,
      'marcacaminhao': truckBrand,
    };
  }

  CustomerLeadModel copyWith({
    num? id,
    num? userId,
    num? customerId,
    DateTime? createdAt,
    String? socialNetwork,
    String? socialNetworkType,
    String? truckBrand,
  }) {
    return CustomerLeadModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      customerId: customerId ?? this.customerId,
      createdAt: createdAt ?? this.createdAt,
      socialNetwork: socialNetwork ?? this.socialNetwork,
      socialNetworkType: socialNetworkType ?? this.socialNetworkType,
      truckBrand: truckBrand ?? this.truckBrand,
    );
  }
}
