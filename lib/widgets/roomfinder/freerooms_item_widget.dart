import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/models/roomfinder/room.dart';

class FreeRoomsItemWidget extends StatelessWidget {
  final Room room;

  FreeRoomsItemWidget(this.room);

  void _countRooms(){
    //todo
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
                  subtitle: Text(
                    //todo
                    //function counting rooms
                    "10 freie Räume",
                    textAlign: TextAlign.right,
                    maxLines: 5,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 20,
                        color: Colors.black,
                        fontWeight: FontWeight.normal),
                  ),
                  trailing: Icon(Icons.arrow_right),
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
                  //onTap: () => _openFeedItem(context),
                  child: Text(
                    //todo
                    //room.faculty
                    "Fakultät Informatik & MatheMatik"
                        "Gebäude K",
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
