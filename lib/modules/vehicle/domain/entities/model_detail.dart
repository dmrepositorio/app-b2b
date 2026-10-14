import 'package:equatable/equatable.dart';

class ModelDetail extends Equatable {
  final int brandId;
  final String? model;
  final String engine;
  final String? configuration;
  final String name;

  const ModelDetail({
    required this.brandId,
    required this.model,
    required this.engine,
    required this.configuration,
    required this.name,
  });

  @override
  List<Object?> get props => [brandId, model, engine, configuration, name];
}
