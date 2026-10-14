// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:

// Package imports:

class SearchResultListNotFound extends StatelessWidget {
  final String? query;
  final String? message;

  const SearchResultListNotFound({
    super.key,
    this.query,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Icon(
          Icons.search_off_rounded,
          size: 80,
        ),
        const SizedBox(height: 20),
        query != null
            ? RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  text: message ?? 'Nenhum produto encontrado para: ',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontWeight: FontWeight.normal,
                      ),
                  children: [
                    TextSpan(
                      text: '$query',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                    ),
                  ],
                ),
              )
            : Text(
                message ?? 'Nenhum produto encontrado.',
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
      ],
    );
  }
}
