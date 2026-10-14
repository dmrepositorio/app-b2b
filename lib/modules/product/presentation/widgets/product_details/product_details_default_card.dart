// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:

class PdpOptionsCard extends StatelessWidget {
  final Widget? child;
  final String? title;
  final double? titleBottomPadding;

  const PdpOptionsCard({
    super.key,
    this.child,
    this.title,
    this.titleBottomPadding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.fromLTRB(10, 10, 10, 3),
      width: MediaQuery.of(context).size.width,
      decoration: const BoxDecoration(
        color: Color.fromARGB(255, 255, 255, 255),
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title ?? '',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color.fromARGB(255, 108, 96, 106),
                ),
          ),
          SizedBox(height: titleBottomPadding ?? 5),
          child ?? const SizedBox.shrink()
        ],
      ),
    );
  }
}
