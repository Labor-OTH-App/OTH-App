import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/models/roomfinder/room.dart';
import 'package:oth_app/models/roomfinder/equipment.dart';

class RoomItemWidget extends StatelessWidget {
  final Room room;

  RoomItemWidget(this.room);

  Widget method2() {
    return Row(
      children: <Widget>[
        Text('You can put other Widgets here'),
        room.equipments.map((item) async => Text(item)).toList(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        // Card with description/content and date
        Padding(
          padding: const EdgeInsets.only(top: 50.0, left: 10.0, right: 10.0),
          child: Card(
            child: Column(
              children: <Widget>[
                ListTile(
                  title: Text(
                    "Raumart: " + room.type + "\n" + "Ausstattung: " + room.equipments.join(', '),
                    style: const TextStyle(
                      color: Colors.black,
                    ),
                  ),
                  subtitle: Text(
                    DateFormat.yMMMEd("de_DE").format(feedItem.date).toString(),
                    textAlign: TextAlign.right,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                        fontWeight: FontWeight.normal),
                  ),
                  onTap: () => _openFeedItem(context),
                ),
              ],
            ),
          ),
        ),
        // show title of feed
        Padding(
          padding: const EdgeInsets.only(top: 5.5, left: 10.0, right: 10.0),
          child: Container(
            width: MediaQuery.of(context).size.width,
            height: 62,
            child: Card(
              elevation: 5,
              color: Theme.of(context).primaryColor,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              child: Padding(
                padding:
                const EdgeInsets.symmetric(horizontal: 22, vertical: 7),
                child: InkWell(
                  onTap: () => _openFeedItem(context),
                  child: Text(
                    feedItem.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 16, letterSpacing: 1.2, color: Colors.white),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
