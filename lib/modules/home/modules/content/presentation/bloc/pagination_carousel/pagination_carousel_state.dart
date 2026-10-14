import 'package:equatable/equatable.dart';

abstract class PaginationCarouselState extends Equatable {}

class PaginationCarouselInitial extends PaginationCarouselState {
  PaginationCarouselInitial();

  @override
  List<Object> get props => [];
}

class PaginationCarouselMoving extends PaginationCarouselState {
  PaginationCarouselMoving();

  @override
  List<Object> get props => [];
}

class PaginationCarouselStoped extends PaginationCarouselState {
  PaginationCarouselStoped();

  @override
  List<Object> get props => [];
}
