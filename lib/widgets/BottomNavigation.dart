import 'package:flutter/material.dart';
import 'package:oth_app/screens/calendar_overview_screen.dart';

class BottomNavigation extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      onTap: (tapIndex) {
        switch (tapIndex) {
          case 0:
            // Navigate to news feed
            break;
          case 1:
            // Navigate to calendar
            Navigator.of(context).pushNamed(CalendarOverviewScreen.routeName);
            break;
          case 2:
            // Navigate to studies
            break;
          case 3:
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
          icon: Icon(Icons.school),
          title: Text("Studium"),
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.settings),
          title: Text("Einstellungen"),
        )
      ],
    );
  }
}
