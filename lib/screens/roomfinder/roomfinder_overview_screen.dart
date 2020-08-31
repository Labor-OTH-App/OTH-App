import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_bloc.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_event.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_state.dart';
import 'package:oth_app/models/roomfinder/filter.dart';
import 'package:oth_app/models/roomfinder/freerooms.dart';
import 'package:oth_app/widgets/loading_indicator.dart';
import 'package:oth_app/widgets/roomfinder/freerooms_filter.dart';
import 'package:oth_app/widgets/roomfinder/freerooms_item_widget.dart';



class RoomFinderOverviewScreen extends StatefulWidget {
  static const routeName = "/roomfinder_overview_screen";

  @override
  _RoomFinderOverviewScreenState createState() =>
      _RoomFinderOverviewScreenState();
}

class _RoomFinderOverviewScreenState extends State<RoomFinderOverviewScreen> {
  Completer<void> _refreshCompleter;
  List<FreeRooms> _freeRoomsItems = new List<FreeRooms>();
  List<FreeRooms> _searchedFreeRooms; //go through all freeRoomsItems and their rooms to find filtered rooms
  bool _searching = false; //true, wenn Eingabe vorhanden
  Filter _selectedFilterInputs; //todo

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
            FreeRoomsFilter(), //get from here all filter infos, give filter var
            _freeRoomsItemsListView(),
          ],
        ),
        onRefresh: _refresh,
      ),
    );
  }

  Widget _appBarView() => AppBar(
      title: Text("RAUMSUCHE"),
      centerTitle: true
  );

  Widget _freeRoomsItemsListView() {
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
          _freeRoomsItems = state.freeRoomsItems; //locale speicherung der rooms
          return _getLoadedContent();
        } else if (state is RoomFinderLoadingError) {
          return _getErrorContent();
        }
        return _getErrorContent();
      },
    );
  }

  //todo
  void _getSearchedRooms(){
    //where rooms like filter -> searchedrooms are ..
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
      itemCount: _searching ? _searchedFreeRooms.length : _freeRoomsItems.length,
      itemBuilder: (BuildContext context, int index) => FreeRoomsItemWidget(
          _searching ? _searchedFreeRooms[index] : _freeRoomsItems[index]),
    );
  }

}
