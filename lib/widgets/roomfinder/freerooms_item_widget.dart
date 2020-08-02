import 'package:flutter/material.dart';
import 'package:oth_app/models/roomfinder/freerooms.dart';
import 'package:oth_app/screens/roomfinder/roomfinder_free_rooms_screen.dart';

class FreeRoomsItemWidget extends StatelessWidget {
  final FreeRooms freeRooms;

  FreeRoomsItemWidget(this.freeRooms);

  void _openFacultyFreeRooms(BuildContext context) {
    Navigator.pushNamed(context, RoomFinderFreeRoomsScreen.routeName,
        arguments: freeRooms);
  }

  void _countRooms() {
    //todo
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        // Card with description/content and date
        Padding(
          padding: const EdgeInsets.only(top: 62.0, left: 10.0, right: 10.0),
          child: Card(
            elevation: 5,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(8)),
            ),
            child: Column(
              children: <Widget>[
                ListTile(
                  title: Text(
                    //todo
                    //function counting rooms
                    freeRooms.letter,
                    textAlign: TextAlign.right,
                    maxLines: 5,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 17,
                        color: Colors.black,
                        fontWeight: FontWeight.normal),
                  ),
                  trailing: Icon(Icons.arrow_forward_ios,
                      color: Colors.black87, size: 20),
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
            height: 70,
            child: Card(
              elevation: 5,
              color: Theme.of(context).primaryColor,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 15, vertical: 7),
                child: InkWell(
                  onTap: () => _openFacultyFreeRooms(context),
                  child: Column(
                    children: <Widget>[
                      Row(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(
                            //todo
                            //room.faculty
                            freeRooms.faculties.toString(),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 20,
                                letterSpacing: 1.2,
                                color: Colors.white),
                          ),
                          Icon(Icons.location_on,
                              size: 25, color: Colors.white),
                        ],
                      ),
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
                          ])
                    ],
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
