// Project imports:
import 'package:app_jspecas/modules/product/domain/entities/part_number_history.dart';

class PartNumberHistoryModel extends PartNumberHistory {
  const PartNumberHistoryModel({
    required String manufacturer,
    required String partNumber,
  }) : super(
          manufacturer: manufacturer,
          partNumber: partNumber,
        );

  factory PartNumberHistoryModel.fromJson(
      {required Map<String, dynamic> json}) {
    return PartNumberHistoryModel(
      manufacturer: json['fabricante'],
      partNumber: json['partnumber'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fabricante': manufacturer,
      'partnumber': partNumber,
    };
  }
}
