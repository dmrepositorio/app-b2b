import 'package:equatable/equatable.dart';

abstract interface class ThemeState extends Equatable {}

class LightTheme extends ThemeState {
  @override
  List<Object?> get props => [];
}

class DarkTheme extends ThemeState {
  @override
  List<Object?> get props => [];
}
