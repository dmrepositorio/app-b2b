import 'package:flutter/material.dart';

class BottomBarItem {
  const BottomBarItem({
    required this.path,
    required this.icon,
    required this.label,
  });

  final String path;
  final Widget icon;
  final String label;
}
