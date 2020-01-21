import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/models/event.dart';
import 'package:oth_app/screens/event_detail_screen.dart';

class EventTile extends StatelessWidget {

  final Event event;
  final Color color;
  final bool roundedCorners;
  final double _listTileHeight = 68.0;

  const EventTile({Key key, this.event, this.color, this.roundedCorners}) : super(key: key);

  String _getTimespanFromDates(DateTime startDate, DateTime endDate) {
    if(startDate.hour == 0 && startDate.minute == 0 && endDate.hour == 0 && endDate.minute == 0)
      return 'ganztägig';
    return '${DateFormat.jm("de_DE").format(event.startDate).toString()} - ${DateFormat.jm("de_DE").format(event.endDate).toString()} Uhr';
  }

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
        subtitle: Text(_getTimespanFromDates(event.startDate, event.endDate)),
        onTap: () {
          Navigator.pushNamed(context, EventDetailScreen.routeName, arguments: event);
        },
      ),
    );
  }
}
