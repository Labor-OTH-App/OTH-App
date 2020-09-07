import 'package:flutter/material.dart';
import 'package:oth_app/models/roomfinder/freerooms.dart';
import 'package:oth_app/screens/roomfinder/roomfinder_detail_rooms_screen.dart';

class OverviewItemWidget extends StatelessWidget {
  final FreeRooms freeRooms;

  OverviewItemWidget(this.freeRooms);

  void _openFacultyFreeRooms(BuildContext context) {
    Navigator.pushNamed(context, RoomFinderDetailRoomsScreen.routeName,
        arguments: freeRooms);
  }

  /*void _openFreeRooms(){
    Navigator.push(context, new MaterialPageRoute(
        builder: (context) =>
        new RoomFinderFreeRoomsScreen(freeRooms))
    );
  }*/

  void _countRooms() {
    //todo
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        // Card with description/content and date
        Padding(
          padding: const EdgeInsets.only(top: 48.0, left: 10.0, right: 10.0),
          child: Container(
            height: 60.0,
            child: Card(
              elevation: 5,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              child: InkWell(
                onTap: () => _openFacultyFreeRooms(context),
                child: Column(
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(top: 20.0, right: 15.0),
                      child: Row(
                        children: <Widget>[
                          Spacer(),
                          Text(
                            //todo
                            freeRooms.rooms.length.toString() + " freie Räume",
                            //(int.parse(freeRooms.letter.substring(8).toString()) + 1).toString() + " freie Räume",
                            textAlign: TextAlign.right,
                            maxLines: 5,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 17,
                                color: Colors.black,
                                fontWeight: FontWeight.normal),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 8.0),
                            child: Icon(Icons.arrow_forward_ios,
                                color: Colors.black87, size: 20),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        // show title of feed
        Padding(
          padding: const EdgeInsets.only(top: 5.0, left: 10.0, right: 10.0),
          child: Container(
            width: MediaQuery.of(context).size.width,
            height: 60,
            child: Card(
              elevation: 5,
              color: Theme.of(context).primaryColor,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                child: Column(
                  children: <Widget>[
                    Row(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(
                            //todo
                            //room.faculty
                            freeRooms.letter,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 20,
                                letterSpacing: 1.2,
                                color: Colors.white),
                          ),
                          GestureDetector(
                            onTap: () {},
                            child: Icon(Icons.location_on,
                                size: 25, color: Colors.white),
                          ),
                        ])
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

}
