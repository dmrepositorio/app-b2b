import 'package:flutter/material.dart';

class BaseLinearLoadingIndicator extends StatelessWidget {
  const BaseLinearLoadingIndicator({super.key});
  @override
  Widget build(BuildContext context) => const LinearProgressIndicator();
}

class BaseLinearLoadingIndicatorWrapper extends StatelessWidget {
  const BaseLinearLoadingIndicatorWrapper({
    super.key,
    required this.isLoading,
    required this.child,
  });

  final bool isLoading;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading) const LinearProgressIndicator(),
      ],
    );
  }
}
