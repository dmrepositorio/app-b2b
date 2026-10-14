import 'package:app_jspecas/modules/home/modules/content/presentation/bloc/pagination_carousel/pagination_carousel_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum TypeMove {
  toLeft,
  toRight,
}

class PaginationCarouselCubit extends Cubit<PaginationCarouselState> {
  late final ScrollController _scrollController;
  bool _isNextPageVisible = false;
  bool _isPreviusPageVisible = false;

  PaginationCarouselCubit({
    required BuildContext context,
  }) : super(
          PaginationCarouselInitial(),
        ) {
    _scrollController = ScrollController(initialScrollOffset: 0);

    _addListenerScroll();
    _initialValidatePosition(context);
  }

  void _addListenerScroll() {
    _scrollController.addListener(
      () {
        if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent) {
          _toggleIsNextVisible(isNextPageVisible: false);
        } else {
          _toggleIsNextVisible(isNextPageVisible: true);
        }

        if (scrollController.position.pixels > 80) {
          _togglePreviusVisible(isPreviusPageVisible: true);
        } else {
          _togglePreviusVisible(isPreviusPageVisible: false);
        }
      },
    );
  }

  void _initialValidatePosition(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        emit(PaginationCarouselMoving());
        if (_scrollController.position.extentTotal >
            MediaQuery.of(context).size.width) {
          _toggleIsNextVisible(isNextPageVisible: true);
        }

        if (_scrollController.position.pixels > 100) {
          _togglePreviusVisible(isPreviusPageVisible: true);
        }
        emit(PaginationCarouselStoped());
      },
    );
  }

  void onTapJumpScroll({
    required BuildContext context,
    bool nextPage = true,
  }) {
    emit(PaginationCarouselMoving());

    final screenWidth = MediaQuery.of(context).size.width;

    final conditionOnEnd = nextPage
        ? _scrollController.position.pixels + (screenWidth * 0.3) >
            _scrollController.position.maxScrollExtent
        : _scrollController.position.pixels - (screenWidth * 0.3) <
            _scrollController.position.minScrollExtent;

    if (conditionOnEnd) {
      _scrollController.animateTo(
        nextPage
            ? _scrollController.position.maxScrollExtent
            : _scrollController.position.minScrollExtent,
        duration: const Duration(seconds: 1),
        curve: Curves.fastOutSlowIn,
      );
    } else {
      _scrollController.animateTo(
        nextPage
            ? _scrollController.position.pixels + (screenWidth * 0.3)
            : _scrollController.position.pixels - (screenWidth * 0.3),
        duration: const Duration(seconds: 1),
        curve: Curves.fastOutSlowIn,
      );
    }
    emit(PaginationCarouselStoped());
  }

  void onLongPressToMove({required TypeMove typeMove}) {
    emit(PaginationCarouselMoving());

    _scrollController.animateTo(
      typeMove == TypeMove.toRight
          ? _scrollController.position.maxScrollExtent
          : _scrollController.position.minScrollExtent,
      duration: const Duration(seconds: 1),
      curve: Curves.fastOutSlowIn,
    );
    emit(PaginationCarouselStoped());
  }

  bool get isNextPageVisible => _isNextPageVisible;
  bool get isPreviusPageVisible => _isPreviusPageVisible;
  ScrollController get scrollController => _scrollController;

  void _toggleIsNextVisible({bool? isNextPageVisible}) {
    if (!(_isNextPageVisible == isNextPageVisible)) {
      emit(PaginationCarouselMoving());

      _isNextPageVisible = isNextPageVisible ?? !_isNextPageVisible;
      emit(PaginationCarouselStoped());
    }
  }

  void _togglePreviusVisible({bool? isPreviusPageVisible}) {
    if (!(_isPreviusPageVisible == isPreviusPageVisible)) {
      emit(PaginationCarouselMoving());

      _isPreviusPageVisible = isPreviusPageVisible ?? !_isPreviusPageVisible;
      emit(PaginationCarouselStoped());
    }
  }
}
