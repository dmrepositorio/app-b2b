import 'package:flutter/material.dart';

class ReturnToTopButton extends StatefulWidget {
  final ScrollController scrollController;

  const ReturnToTopButton({
    super.key,
    required this.scrollController,
  });

  @override
  State<ReturnToTopButton> createState() => _ReturnToTopButtonState();
}

class _ReturnToTopButtonState extends State<ReturnToTopButton> {
  bool isScrolling = false;

  ScrollController get scrollController => widget.scrollController;

  @override
  void initState() {
    super.initState();
    scrollController.addListener(_scrollListener);
  }

  void _scrollListener() {
    if (mounted) {
      setState(() {
        isScrolling = scrollController.offset > 0;
      });
    }
  }

  @override
  void dispose() {
    scrollController.removeListener(_scrollListener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: isScrolling ? 1 : 0,
      duration: const Duration(milliseconds: 300),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: FloatingActionButton(
          heroTag: 'scroll_up',
          onPressed: () {
            scrollController.animateTo(
              0,
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOut,
            );
          },
          child: const Icon(Icons.arrow_upward_rounded),
        ),
      ),
    );
  }
}
