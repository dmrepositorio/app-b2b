import 'package:app_jspecas/core/messenger/data/models/parameter_messenge_model.dart';
import 'package:app_jspecas/core/messenger/domain/entities/messenge_send.dart';

class MessengeSendingModel extends MessengeSending {
  const MessengeSendingModel({
    required final String phone,
    required final String namespace,
    required final String elementName,
    required final String message,
    required final List<ParameterMessengeModel> parameters,
  }) : super(
          phone: phone,
          namespace: namespace,
          elementName: elementName,
          message: message,
          parameters: parameters,
        );

  factory MessengeSendingModel.fromEntity(MessengeSending entity) {
    return MessengeSendingModel(
      phone: entity.phone,
      namespace: entity.namespace,
      elementName: entity.elementName,
      message: entity.message,
      parameters: entity.parameters
          .map((paramEntity) => ParameterMessengeModel.fromEntity(paramEntity))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'phone': phone,
      'namespace': namespace,
      'elementName': elementName,
      'message': message,
      'parameters': parameters
          .map((item) => ParameterMessengeModel.fromEntity(item))
          .toList(),
    };
  }
}
