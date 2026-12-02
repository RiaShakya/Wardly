import 'package:flutter/material.dart';

class CustomBottomNav extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const CustomBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const Color green = Color(0xFF07834B);

  static const List<BottomNavigationBarItem> items = [
    BottomNavigationBarItem(
      icon: Icon(Icons.home_outlined),
      activeIcon: Icon(Icons.home_rounded),
      label: 'Home',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.assignment_outlined),
      activeIcon: Icon(Icons.assignment_rounded),
      label: 'Reports',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.campaign_outlined),
      activeIcon: Icon(Icons.campaign_rounded),
      label: 'Notices',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.track_changes_outlined),
      activeIcon: Icon(Icons.track_changes_rounded),
      label: 'Projects',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.menu_rounded),
      activeIcon: Icon(Icons.menu_open_rounded),
      label: 'More',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: green,
      unselectedItemColor: Colors.grey,
      backgroundColor: Theme.of(context).cardColor,
      selectedFontSize: 11,
      unselectedFontSize: 11,
      elevation: 8,
      items: items,
    );
  }
}