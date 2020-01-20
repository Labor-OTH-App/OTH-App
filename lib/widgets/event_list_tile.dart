import 'package:flutter/material.dart';
import 'package:oth_app/models/event.dart';
import 'package:oth_app/screens/event_detail_screen.dart';

class EventTile extends StatelessWidget {

  final Event event;
  final Color color;
  final bool roundedCorners;
  final double _listTileHeight = 68.0;

  const EventTile({Key key, this.event, this.color, this.roundedCorners}) : super(key: key);

  String _getTimespanFromDates(DateTime startDate, DateTime endDate) {
    String timespan ='';
    if(startDate.hour == 0 && startDate.minute == 0 && endDate.hour == 0 && endDate.minute == 0)
      return 'ganztägig';
    timespan += '${startDate.hour}:';
    if(startDate.minute != 0)
      timespan += '${startDate.minute} - ';
    else
      timespan += '00 - ';
    timespan += '${endDate.hour}:';
    if(endDate.minute != 0)
      timespan += '${endDate.minute} Uhr';
    else
      timespan += '00 Uhr';
    return timespan;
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
          // TODO: handle tap
          print(event.name + ' tapped');
        },
      ),
    );
  }
}
