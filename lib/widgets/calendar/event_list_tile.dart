import 'package:flutter/material.dart';
import 'package:oth_app/helpers/calendar/date_helper.dart';
import 'package:oth_app/models/calendar/event.dart';
import 'package:oth_app/screens/calendar/event_detail_screen.dart';

class EventTile extends StatelessWidget {

  final Event event;
  final Color color;
  final bool roundedCorners;
  final double _listTileHeight = 68.0;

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
        contentPadding: const EdgeInsets.only(left: 47.0),
        title: Text(event.name, maxLines: 1, overflow: TextOverflow.ellipsis,),
        subtitle: Text(DateHelper.getFormattedHourString(event)),
        onTap: () {
          Navigator.pushNamed(context, EventDetailScreen.routeName, arguments: event);
        },
      ),
    );
  }
}
