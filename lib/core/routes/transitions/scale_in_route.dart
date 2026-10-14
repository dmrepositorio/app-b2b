// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:go_router/go_router.dart';

class ScaleInRoute extends CustomTransitionPage {
  ScaleInRoute({
    required Widget child,
    Duration duration = const Duration(milliseconds: 300),
  }) : super(
          child: child,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return ScaleTransition(
              scale: animation,
              child: child,
            );
          },
          transitionDuration: duration,
        );
}
