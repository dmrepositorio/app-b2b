// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:gap/gap.dart';
import 'package:html/parser.dart';

// Project imports:

class ProductExceptionModal extends StatefulWidget {
  final String title;
  final String message;

  const ProductExceptionModal({
    super.key,
    required this.title,
    required this.message,
  });

  @override
  State<ProductExceptionModal> createState() => _ProductExceptionModalState();

  static Future<void> show({
    required BuildContext context,
    required String message,
    required String title,
  }) {
    return showDialog(
      context: context,
      builder: (context) => ProductExceptionModal(
        title: title,
        message: message,
      ),
    );
  }
}

class _ProductExceptionModalState extends State<ProductExceptionModal> {
  // late String _parsedMessage;
  // late String _parsedTitle;
  // late String _parsedCause;
  // late String _parsedSolution;
  // late String _parsedInformation;

  @override
  void initState() {
    // _parsedMessage = widget.message.split('<br><br><br>')[0];

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    try {
      return AlertDialog(
        title: Text(
          parse(widget.message.split('<br><br>')[1]).documentElement!.text,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        contentPadding:
            const EdgeInsets.only(left: 24, right: 24, bottom: 4, top: 10),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                parse(widget.message.split('<br><br><br>')[0].split('ORA')[0])
                    .documentElement!
                    .text
                    .replaceAll('\n', ''),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(),
              ),
              const Gap(10),
              Text(
                parse(widget.message
                        .split('<br><br>')[2]
                        .replaceAll('<br>', '\n'))
                    .documentElement!
                    .text,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(),
              ),
              const Gap(10),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: parse(widget.message
                              .split('<br><br>')[3]
                              .replaceAll('<br>', '\n'))
                          .documentElement!
                          .text
                          .split(': ')[0],
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontSize: 16,
                          ),
                    ),
                    TextSpan(
                      text: parse(widget.message
                              .split('<br><br>')[3]
                              .replaceAll('<br>', '\n'))
                          .documentElement!
                          .text
                          .split(': ')[1],
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                    ),
                  ],
                ),
              ),
              const Gap(10),
              Text(
                parse(widget.message
                        .split('<br><br>')[4]
                        .replaceAll('<br>', '\n'))
                    .documentElement!
                    .text,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(),
              ),
              // const Gap(100),
              // Text(
              //   parse(widget.message
              //           // .replaceAll('<br><br><br>', '\n')
              //           .replaceAll('<br>', '😭'))
              //       .documentElement!
              //       .text,
              //   style: Theme.of(context).textTheme.bodySmall,
              // ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('OK'),
          ),
        ],
      );
    } catch (e) {
      return AlertDialog(
        title: Text(
          widget.title,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        content: Text(
          parse(widget.message).documentElement!.text,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(),
        ),
      );
    }
  }
}
