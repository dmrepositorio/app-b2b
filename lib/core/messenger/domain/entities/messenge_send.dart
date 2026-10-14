import 'package:app_jspecas/core/messenger/domain/entities/parameter_messenge.dart';
import 'package:equatable/equatable.dart';

class MessengeSending extends Equatable {
  final String phone;
  final String namespace;
  final String elementName;
  final String message;
  final List<ParameterMessenge> parameters;

  const MessengeSending({
    required this.phone,
    required this.namespace,
    required this.elementName,
    required this.message,
    required this.parameters,
  });

  @override
  List<Object?> get props => [
        phone,
        namespace,
        elementName,
        message,
        parameters,
      ];
}
