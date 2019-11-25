import 'package:flutter/material.dart';


class BottomNavigation extends StatefulWidget {
  final Function tapHandler;

  BottomNavigation(this.tapHandler);

  @override
  _BottomNavigationState createState() => _BottomNavigationState();
}

class _BottomNavigationState extends State<BottomNavigation> {
  var tappedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      onTap: (tapIndex) {
        // Update Bar
        tappedIndex = tapIndex;
        widget.tapHandler(tapIndex);
      },
      items: [
        BottomNavigationBarItem(
          icon: Icon(
            Icons.rss_feed,
            color: tappedIndex == 0 ? Theme.of(context).accentColor : null,
          ),
          title: Text(
            "News",
            style: TextStyle(color: tappedIndex == 0 ? Theme.of(context).accentColor : null,),
          ),
        ),
        BottomNavigationBarItem(
          icon: Icon(
            Icons.calendar_today,
            color: tappedIndex == 1 ? Theme.of(context).accentColor : null,
          ),
          title: Text(
            "Kalender",
            style: TextStyle(color: tappedIndex == 1 ? Theme.of(context).accentColor : null,),
          ),
        ),
        BottomNavigationBarItem(
          icon: Icon(
            Icons.school,
            color: tappedIndex == 2 ? Theme.of(context).accentColor : null,
          ),
          title: Text(
            "Studium",
            style: TextStyle(color: tappedIndex == 2 ? Theme.of(context).accentColor : null,),
          ),
        ),
        BottomNavigationBarItem(
          icon: Icon(
            Icons.settings,
            color: tappedIndex == 3 ? Theme.of(context).accentColor : null,
          ),
          title: Text(
            "Einstellungen",
            style: TextStyle(color: tappedIndex == 3 ? Theme.of(context).accentColor : null,),
          ),
        )
      ],
    );
  }
}
