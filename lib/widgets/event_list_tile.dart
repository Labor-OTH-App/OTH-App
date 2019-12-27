import 'package:flutter/material.dart';
import 'package:oth_app/models/event.dart';
import 'package:oth_app/screens/event_detail_screen.dart';

class EventTile extends StatelessWidget {

  final Event event;
  final Color color;
  final bool roundedCorners;
  final double _listTileHeight = 45.0;

  const EventTile({Key key, this.event, this.color, this.roundedCorners}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    //TODO: rebuild with custom ListTile
    return Container(
      decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(roundedCorners ? 8.0 : 0.0),
            bottomRight: Radius.circular(roundedCorners ? 8.0 : 0.0),
          )
      ),
      height: _listTileHeight,
      child: ListTile(
        title: Padding(
          padding: const EdgeInsets.only(bottom: 10.0),
          child: Text(event.name),
        ),
        leading: Padding(
          padding: const EdgeInsets.only(bottom: 10.0),
          child: Icon(Icons.event),
        ),
        trailing: Padding(
          padding: const EdgeInsets.only(bottom: 10.0),
          child: IconButton(
            icon: Icon(Icons.more_horiz),
            onPressed: () {
              // TODO: handle tap
              print('more options pressed');
            },
          ),
        ),
        onTap: () {
          Navigator.pushNamed(context, EventDetailScreen.routeName, arguments: event);
          // TODO: handle tap
          print(event.name + ' tapped');
        },
      ),
    );
  }
}
