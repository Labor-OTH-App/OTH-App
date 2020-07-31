import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_bloc.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_event.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_state.dart';
import 'package:oth_app/models/roomfinder/room.dart';
import 'package:oth_app/widgets/loading_indicator.dart';
import 'package:oth_app/widgets/roomfinder/freerooms_item_widget.dart';
//import 'package:oth_app/widgets/roomfinder/freerooms_filter.dart';
//import 'package:oth_app/widgets/rss_feed/faculty_filter_dialog.dart';
//import 'package:oth_app/widgets/rss_feed/feed_item_widget.dart';

class RoomFinderOverviewScreen extends StatefulWidget {
  static const routeName = "/roomfinder_overview_screen";

  @override
  _RoomFinderOverviewScreenState createState() =>
      _RoomFinderOverviewScreenState();
}

class _RoomFinderOverviewScreenState extends State<RoomFinderOverviewScreen> {
  Completer<void> _refreshCompleter;
  List<Room> _rooms;
  List<Room> _searchedRooms; //ergebnisse der filterung hier
  bool _searching = false; //true, wenn Eingabe vorhanden
  String dropdownValue;
  List<String> _roomTypeFilter = [
    'Keine Auswahl',
    'Hörsaal',
    'ZIP-Pool',
    'Labor'
  ];
  List<String> _equipmentFilter = ['Keine Auswahl', 'Beamer', 'Drucker'];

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
        child: ListView(
          primary: true,
          children: <Widget>[
            _roomFilter(),
            _feedItemsListView(),
          ],
        ),
        onRefresh: _refresh,
      ),
    );
  }

  Widget _appBarView() => AppBar(title: Center(child: Text("RAUMSUCHE")));

  //suchfunktion nach suchbutton mit den eigenschaften der filterauswahl roomsliste (speicherung in der searchedRooms)
  Widget _roomFilter() {
    return Padding(
      padding: const EdgeInsets.only(top: 10, left: 15.0, right: 15.0),
      child: Container(
        //stylen, abgerundeten Rand & Farbe siehe https://medium.com/jlouage/flutter-boxdecoration-cheat-sheet-72cedaa1ba20
        decoration: BoxDecoration(
            color: Colors.black26, borderRadius: BorderRadius.circular(8)),
        height: 150,
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            children: <Widget>[
              Row( //3 Rows mit Textfield zb, siehe hierzu Phillip widgets/timetable/subjectform
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  _dropDown("Raumart", _roomTypeFilter),
                  _dropDown("Ausstattung", _equipmentFilter)
                ],
              ),
              Spacer(),
              Row( //3 Rows mit Textfield zb, siehe hierzu Phillip widgets/timetable/subjectform
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  _dropDown("Tag", _roomTypeFilter),
                  //_dropDown("Beginn", _equipmentFilter),
                  _dropDown("Ende", _equipmentFilter)
                ],
              ),
              Spacer(),
              Row( //3 Rows mit Textfield zb, siehe hierzu Phillip widgets/timetable/subjectform
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  _dropDown("Suche", _roomTypeFilter),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _feedItemsListView() {
    return BlocBuilder(
      bloc: BlocProvider.of<RoomFinderBloc>(context),
      builder: (BuildContext context, RoomFinderState state) {
        if (state is RoomFinderUninitialized) {
          return _getLoadingContent();
        } else if (state is RoomFinderLoading) {
          return _getLoadingContent();
        } else if (state is RoomFinderLoaded) {
          _refreshCompleter.complete();
          _refreshCompleter = Completer();
          _rooms = state.rooms; //locale speicherung der rooms
          return _getLoadedContent();
        } else if (state is RoomFinderLoadingError) {
          return _getErrorContent();
        }
        return _getErrorContent();
      },
    );
  }

  Widget _getLoadingContent() {
    return Center(
      child: LoadingIndicator(context).get(),
    );
  }

  Widget _getErrorContent() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Text(
          "Ups! Es ist leider ein Fehler aufgetreten.\n Probier's später nochmal."),
    );
  }

  Widget _getLoadedContent() {
    return ListView.builder(
      primary: false,
      shrinkWrap: true,
      itemCount: _searching ? _searchedRooms.length : _rooms.length,
      itemBuilder: (BuildContext context, int index) => FreeRoomsItemWidget(
          _searching ? _searchedRooms[index] : _rooms[index]),
    );
  }

  Widget _dropDown(String _startvalue, List<String> _filterItems) {
    return Container(
        width: 170.0,
        height: 35,
        decoration: BoxDecoration(
            color: Colors.grey[100], borderRadius: BorderRadius.circular(8)),
        child: DropdownButtonHideUnderline(
          child: DropdownButton(
            hint: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                _startvalue,
                style: TextStyle(color: Colors.grey),
              ),
            ),
            value: dropdownValue,
            icon: Padding(
              padding: const EdgeInsets.only(left: 8.0, right: 2.0),
              child: Icon(Icons.keyboard_arrow_down),
            ),
            iconSize: 30,
            elevation: 16,
            style: TextStyle(color: Colors.black12),
            onChanged: (String newValue) {
              setState(() {
                dropdownValue = newValue;
              });
            },
            items: _filterItems.map((String value) {
              return DropdownMenuItem(
                value: value,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    value,
                    style: TextStyle(color: Colors.black),
                  ),
                ),
              );
            }).toList(),
          ),
        ));
  }
}
