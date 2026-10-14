import 'package:flutter/material.dart';

class TitleComponents extends StatelessWidget {
  final String title;
  final double fontSize;
  final MainAxisAlignment? titleAlign;
  const TitleComponents({
    super.key,
    required this.title,
    this.fontSize = 22,
    this.titleAlign,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: titleAlign ?? MainAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8, left: 22),
          child: Text(
            title,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: fontSize,
                  fontWeight: FontWeight.w600,
                ),
            textAlign: TextAlign.start,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
