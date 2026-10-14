import 'package:app_jspecas/core/messenger/domain/entities/parameter_messenge.dart';

class ParameterMessengeModel extends ParameterMessenge {
  const ParameterMessengeModel({
    required final String type,
    required final String text,
    final String? payload,
    final String? currency,
    final String? dateTime,
  }) : super(
          type: type,
          text: text,
          payload: payload,
          currency: currency,
          dateTime: dateTime,
        );

  factory ParameterMessengeModel.fromEntity(ParameterMessenge entity) {
    return ParameterMessengeModel(
      type: entity.type,
      text: entity.text,
      payload: entity.payload,
      currency: entity.currency,
      dateTime: entity.dateTime,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'text': text,
      'payload': payload,
      'currency': currency,
      'dateTime': dateTime,
    };
  }
}
