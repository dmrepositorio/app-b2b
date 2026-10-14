import 'package:flutter/material.dart';
import 'package:jslabs_theme/widgets/bottom_bar/bottom_bar_item.dart';

class BottomBar extends StatelessWidget {
  const BottomBar({
    super.key,
    required this.currentIndex,
    required this.tabs,
    required this.onItemTapped,
  });

  final int currentIndex;
  final List<BottomBarItem> tabs;
  final void Function(int tabIndex, {bool isRail}) onItemTapped;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: (i) => onItemTapped(i),
      destinations: [
        for (final tab in tabs)
          NavigationDestination(icon: tab.icon, label: tab.label),
      ],
    );
  }
}
