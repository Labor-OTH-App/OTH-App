import 'package:flutter/material.dart';

class BottomNavigation extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      onTap: (tapIndex) {
        switch (tapIndex) {
          case 0:
            // Navigate to news feed
            break;
          case 1:
            // Navigate to calendar
            break;
          case 2:
            // Navigate to settings
            break;
        }
      },
      items: [
        BottomNavigationBarItem(
          icon: Icon(Icons.rss_feed),
          title: Text("News"),
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.calendar_today),
          title: Text("Kalender"),
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.settings),
          title: Text("Einstellungen"),
        )
      ],
    );
  }
}
