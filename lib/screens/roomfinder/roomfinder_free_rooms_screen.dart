import 'package:flutter/material.dart';
import 'package:oth_app/models/roomfinder/freerooms.dart';
import 'package:oth_app/models/roomfinder/room.dart';
import 'package:oth_app/widgets/roomfinder/room_item_widget.dart';

class RoomFinderFreeRoomsScreen extends StatelessWidget {
  static const routeName = "/roomfinder_free_rooms_screen";
  FreeRooms freeRooms;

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


  Widget _roomItemsListView() {
    //todo
    List<Room> rooms = freeRooms.rooms as List<Room> ;
    return ListView.builder(
      primary: false,
      shrinkWrap: true,
      itemCount: rooms.length,
      itemBuilder: (BuildContext context, int index) => RoomItemWidget(rooms[index]),
    );
  }

}