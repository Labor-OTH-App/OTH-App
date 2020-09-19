import 'package:flutter/material.dart';
import 'package:oth_app/models/roomfinder/building.dart';
import 'package:oth_app/widgets/roomfinder/room_item_widget.dart';


class RoomFinderDetailRoomsScreen extends StatefulWidget {
  static const routeName = "/roomfinder_free_rooms_screen";

  @override
  _RoomFinderDetailRoomsScreenState createState() => _RoomFinderDetailRoomsScreenState();
}

class _RoomFinderDetailRoomsScreenState extends State<RoomFinderDetailRoomsScreen> {
  Building freeRooms;

  @override
  Widget build(BuildContext context) {
    freeRooms = ModalRoute.of(context).settings.arguments;
    return Scaffold(
      appBar: _appBarView(),
      body: ListView(
        primary: true,
        children: <Widget>[
          _roomItemsListView(),
        ],
      ),
    );
  }

  Widget _appBarView() => AppBar(
    title: Text(freeRooms.letter), //freeRooms.faculties.join(',').toString()
    centerTitle: true
  );

  Widget _roomItemsListView() => ListView.builder(
    primary: false,
    shrinkWrap: true,
    itemCount: freeRooms.rooms.length,
    itemBuilder: (BuildContext context, int index) =>
        RoomItemWidget(freeRooms.rooms[index]),
  );
}
