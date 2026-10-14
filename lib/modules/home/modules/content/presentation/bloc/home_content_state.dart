import 'package:app_jspecas/core/errors/failures.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

abstract class HomeContentState extends Equatable {}

class HomeContentInitial extends HomeContentState {
  HomeContentInitial();

  @override
  List<Object> get props => [];
}

class HomeContentLoading extends HomeContentState {
  final List<Widget> homeContentComponents;

  HomeContentLoading({required this.homeContentComponents});

  @override
  List<Object> get props => [homeContentComponents];
}

class HomeContentLoaded extends HomeContentState {
  final List<Widget> homeContentComponents;

  HomeContentLoaded({required this.homeContentComponents});

  @override
  List<Object> get props => [homeContentComponents];
}

class HomeContentEmpty extends HomeContentState {

  HomeContentEmpty();

  @override
  List<Object> get props => [];
}

class HomeContentError extends HomeContentState implements BaseStateError {
  @override
  final String title;

  @override
  final String message;

  HomeContentError({
    required this.title,
    required this.message,
  });

  @override
  List<Object> get props => [message];
}

class HomeCategorySeeMore extends HomeContentState {
  final bool seeMore;
  final int listLength;

  HomeCategorySeeMore({this.seeMore = false, this.listLength = 8});

  @override
  List<Object> get props => [];
}


class CarouselIndexPosition extends HomeContentState {
  final int indexCarousel;

  CarouselIndexPosition({this.indexCarousel = 0});

  @override
  List<Object> get props => [];
}



