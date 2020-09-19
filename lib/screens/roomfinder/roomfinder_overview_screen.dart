import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_bloc.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_event.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_state.dart';
import 'package:oth_app/models/roomfinder/filter.dart';
import 'package:oth_app/models/roomfinder/building.dart';
import 'package:oth_app/widgets/loading_indicator.dart';
import 'package:oth_app/widgets/roomfinder/freerooms_filter.dart';
import 'package:oth_app/widgets/roomfinder/overview_item_widget.dart';

class RoomFinderOverviewScreen extends StatefulWidget {
  static const routeName = "/roomfinder_overview_screen";

  @override
  _RoomFinderOverviewScreenState createState() =>
      _RoomFinderOverviewScreenState();
}

class _RoomFinderOverviewScreenState extends State<RoomFinderOverviewScreen> {
  Completer<void> _refreshCompleter;
  List<Building> _freeRoomsItems = new List<Building>();
  List<Building>_searchedFreeRooms; //go through all freeRoomsItems and their rooms to find filtered rooms
  bool _searching = false; //true, wenn Eingabe vorhanden
  Filter _selectedFilterInputs = new Filter(); //todo

  @override
  void initState() {
    _refreshCompleter = Completer<void>();
    super.initState();
  }

  Future _refresh() async {
    BlocProvider.of<RoomFinderBloc>(context).add(UpdateRoomFinder());
    return _refreshCompleter.future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _appBarView(),
      body: new RefreshIndicator(
        color: Theme.of(context).primaryColor,
        child: Column(
          children: <Widget>[
            const FreeRoomsFilter(), //get from here all filter infos, give filter var
            Expanded(
              child: _freeRoomsItemsListView(),
            ),
          ],
        ),
        onRefresh: _refresh,
      ),
    );
  }

  Widget _appBarView() => AppBar(title: Text("RAUMSUCHE"), centerTitle: true);

  Widget _freeRoomsItemsListView() {
    return BlocConsumer(
      bloc: BlocProvider.of<RoomFinderBloc>(context),
      builder: (BuildContext context, RoomFinderState state) {
        if (state is RoomFinderUninitialized) {
          return _getLoadingContent();
        } else if (state is RoomFinderLoading) {
          return _getLoadingContent();
        } else if (state is RoomFinderLoaded) {
          _refreshCompleter.complete();
          _refreshCompleter = Completer();
          _freeRoomsItems = state.buildings; //locale speicherung der rooms
          return _getLoadedContent();
        } else if (state is RoomFinderLoadingError) {
          return _getErrorContent();
        }
        return _getErrorContent();
      },
      listener: (BuildContext context, RoomFinderState state) {
        if (state is RoomFinderUninitialized) {
          return _getLoadingContent();
        } else if (state is RoomFinderLoading) {
          return _getLoadingContent();
        } else if (state is RoomFinderLoaded) {
          _refreshCompleter.complete();
          _refreshCompleter = Completer();
          _freeRoomsItems = state.buildings; //locale speicherung der rooms
          return _getLoadedContent();
        } else if (state is RoomFinderLoadingError) {
          return _getErrorContent();
        }
        return _getErrorContent();
      },
    );
  }

  Widget _getLoadingContent() => Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          LoadingIndicator(context).get(),
          SizedBox(height: 8.0),
          Text(
            "Gebäude werden geladen..",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20),
          ),
        ],
      ));

  Widget _getErrorContent() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: Text(
          "Ups! Beim Laden der Gebäude ist leider ein Fehler aufgetreten.\n Probier's später nochmal.",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }

  Widget _getLoadedContent() {
    return ListView.builder(
      primary: false,
      shrinkWrap: true,
      itemCount:
          _searching ? _searchedFreeRooms.length : _freeRoomsItems.length,
      itemBuilder: (BuildContext context, int index) => OverviewItemWidget(
            _searching ? _searchedFreeRooms[index] : _freeRoomsItems[index])
    );
    //_freeRoomsItems[index].rooms = _groupedRooms(_freeRoomsItems[index]);
  }


  /*List<Room> _groupedRooms(FreeRooms freeRooms) {
    List<Room> groupedFreeRooms = new List<Room>(); //all rooms from one faculty grouped by roomName
    Map<String, List<Room>> mappedRooms = {};
    Room curRoom = null;

    for (Room room in freeRooms.rooms) {
      //mapping per room name
      if (mappedRooms.containsKey(room.name)) {
        mappedRooms[room.name].add(room);
      } else {
        List<Room> curRoomList = new List<Room>();
        curRoomList.add(room);
        mappedRooms[room.name] = curRoomList;
      }
    }
    //add to groupedRooms distinct rooms but with timesList
    for (var entry in mappedRooms.entries) {
      curRoom = entry.value[0]; //first value as room
      curRoom.timesList.clear();
      if (entry.value.length >= 1) {
        //key has more than one room
        for (int v = 0; v < entry.value.length; v++) {
          curRoom.timesList.add(entry.value[v].times); //add all times of a room
        }
      }
      groupedFreeRooms.add(curRoom);
    };
    return groupedFreeRooms;
  }
  */
}
