import 'package:flutter/material.dart';
import 'package:oth_app/models/roomfinder/freerooms.dart';
import 'package:oth_app/models/roomfinder/room.dart';
import 'package:oth_app/widgets/roomfinder/room_item_widget.dart';

class RoomFinderFreeRoomsScreen extends StatelessWidget {
  static const routeName = "/roomfinder_free_rooms_screen";
  FreeRooms freeRooms; //all rooms from one faculty
  List<Room> groupedRooms = new List<Room>(); //all rooms from one faculty grouped by roomName

  @override
  Widget build(BuildContext context) {
    freeRooms = ModalRoute.of(context).settings.arguments;
    _groupedFreeRoom();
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
    List<Room> rooms = groupedRooms;
    return ListView.builder(
      primary: false,
      shrinkWrap: true,
      itemCount: rooms.length,
      itemBuilder: (BuildContext context, int index) =>
          RoomItemWidget(rooms[index]),
    );
  }

  //map rooms with same room name and put togehter their times, return new roomlist
  void _groupedFreeRoom() {
    Map<String, List<Room>> mappedRooms = {};
    for (Room room in freeRooms.rooms) { //mapping per room name
      if (mappedRooms.containsKey(room.name)) {
        mappedRooms[room.name].add(room);
      } else {
        List<Room> curRoomList = new List<Room>();
        curRoomList.add(room);
        mappedRooms[room.name] = curRoomList;
      }
    }
    //add to groupedRooms distinct rooms but with timesList
    for (var entry in mappedRooms.entries){
        Room curRoom = entry.value[0];
        if(entry.value.length>1){
          for (int v = 1; v < entry.value.length; v++){
            curRoom.timesList.add(entry.value[v].times);
          }
        }
        groupedRooms.add(curRoom);
      };
  }
}
