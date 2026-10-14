import 'package:flutter/material.dart';

class BaseListTileTextInfo extends StatelessWidget {
  const BaseListTileTextInfo({
    super.key,
    this.field,
    this.value,
    this.title,
    this.subTitle,
    this.subtitle,
    this.initialValue,
    this.trailing,
    this.large = false,
    this.compact = false,
    this.dense = false,
    this.horizontal = false,
  });

  final String? field;
  final String? value;
  final String? title;
  final String? subTitle;
  final Widget? subtitle;
  final String? initialValue;
  final Widget? trailing;
  final bool large;
  final bool compact;
  final bool dense;
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    final label = field ?? title ?? '';
    final content = value ?? initialValue ?? '';
    return ListTile(
      dense: dense,
      title: Text(label, style: large ? Theme.of(context).textTheme.titleMedium : null),
      subtitle: Text(content),
      trailing: trailing,
    );
  }
}
