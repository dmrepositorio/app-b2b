import 'package:equatable/equatable.dart';

class Model extends Equatable {
  final String name;
  final List<String> engines;

  const Model({
    required this.name,
    required this.engines,
  });

  @override
  List<Object?> get props => [name, engines];
}
