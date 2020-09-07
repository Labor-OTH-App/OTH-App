import 'package:flutter/material.dart';
import 'package:oth_app/models/roomfinder/freerooms.dart';
import 'package:oth_app/widgets/roomfinder/room_item_widget.dart';

class RoomFinderDetailRoomsScreen extends StatelessWidget {
  static const routeName = "/roomfinder_free_rooms_screen";
  FreeRooms freeRooms; //all rooms from one faculty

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
      centerTitle: true);

  //create for each room from one faculty a distinct RoomItem
  Widget _roomItemsListView() {
    return ListView.builder(
      primary: false,
      shrinkWrap: true,
      itemCount: freeRooms.rooms.length,
      itemBuilder: (BuildContext context, int index) =>
          RoomItemWidget(freeRooms.rooms[index]),
    );
  }


}
