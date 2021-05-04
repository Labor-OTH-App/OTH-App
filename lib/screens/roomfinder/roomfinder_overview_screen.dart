import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/meta/meta_bloc.dart';
import 'package:oth_app/blocs/meta/meta_state.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_bloc.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_event.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_state.dart';
import 'package:oth_app/main.dart';
import 'package:oth_app/models/roomfinder/building.dart';
import 'package:oth_app/models/roomfinder/equipment.dart';
import 'package:oth_app/widgets/loading_indicator.dart';
import 'package:oth_app/widgets/roomfinder/freerooms_filter.dart';
import 'package:oth_app/widgets/roomfinder/overview_item_widget.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';
import 'package:oth_app/providers/config.dart';

class RoomFinderOverviewScreen extends StatefulWidget {
  static const routeName = "/roomfinder_overview_screen";

  @override
  _RoomFinderOverviewScreenState createState() =>
      _RoomFinderOverviewScreenState();
}

class _RoomFinderOverviewScreenState extends State<RoomFinderOverviewScreen> {
  // PDF Url for the campus plan
  static const String campusPlanUrl = "https://www.oth-regensburg.de/fileadmin/user_upload/OTH_Regensburg_Gebaeudeuebersicht_2019.pdf";

  Completer<void> _refreshCompleter;
  List<Building> _freeRoomsItems = new List<Building>.empty(growable: true);
  List<Building>_searchedFreeRooms; //go through all freeRoomsItems and their rooms to find filtered rooms
  bool _searching = false; //true, wenn Eingabe vorhanden

  List<Equipment> _equipmentFilter;
  List<String> _roomTypeFilter;

  @override
  void initState() {
    _refreshCompleter = Completer<void>();
    super.initState();
    SchedulerBinding.instance.addPostFrameCallback((_) => _showDeactivateMessageDialog(context));
  }

  // Sorting the Building after your selected Faculty (e.x. first all Faculty 'IM' instead of the Building Letter)
  void sortSelectedFacultyRoomsFirst(List<Building> buildingList){
    var config = Provider.of<Config>(context, listen: false);
    String selectedFaculty = config.getSelectedFaculty();
      buildingList.sort((a, b) {
        bool buildingOne = a.faculties.contains(selectedFaculty) ? true : false;
        bool buildingTwo = b.faculties.contains(selectedFaculty) ? true : false;
        // Compare if one of the instances contains the selectedFaculty
        if (buildingOne && buildingTwo){
          return -1;
        } else if (buildingTwo == true){
          return 1;
        }
        return -1;
      });
  }

  Future _refresh() async {
    BlocProvider.of<RoomFinderBloc>(context).add(UpdateRoomFinder());
    return _refreshCompleter.future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("LERNRAUMSUCHE"),
        actions: <Widget>[
          IconButton(
            icon: Icon(Icons.map),
            onPressed: () => launch(campusPlanUrl)/*Navigator.pushNamed(
              context,
              ShowPdfFromUrlScreen.routeName,
              arguments: PdfScreenArguments(title: "CAMPUSPLAN", pdfUrl: campusPlanUrl, errorMessage: "Ups, der Campusplan konnte nicht geladen werden. Bist du mit dem Internet verbunden?"),
            ),*/
          )
        ],
        centerTitle: true,
      ),
      body: new RefreshIndicator(
          child: BlocBuilder(
            bloc: BlocProvider.of<MetaDataBloc>(context),
            builder: (BuildContext context, MetaDataState state) {
              if (state is MetaDataUninitialized)
                return _getLoadingContent();
              else if (state is MetaDataLoading)
                return _getLoadingContent();
              else if (state is MetaDataLoaded) {
                _refreshCompleter.complete();
                _refreshCompleter = Completer();
                this._equipmentFilter = state.metaData.equipments;
                this._roomTypeFilter = state.metaData.roomTypes;
                return _getLoadedContent();
              }
              else if (state is MetaDataLoadingError) {
                _refreshCompleter.complete();
                _refreshCompleter = Completer();
                return _getErrorContent();
              }
              else {
                return _getErrorContent();
              }
            },
          ),
          onRefresh: _refresh,
      )

    );
  }

  Widget _getLoadedContent() {
    return Column(
        children: <Widget>[
          FreeRoomsFilter(
            this._equipmentFilter,
            this._roomTypeFilter
          ), //get from here all filter infos, give filter var
          Expanded(
            child: _freeRoomsItemsListView(),
          ),
        ],
    );
  }

  Widget _getLoadingContent() => Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          LoadingIndicator(context).get(),
          SizedBox(height: 8.0),
          Text(
            "Daten werden geladen..",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20),
          ),
        ],
      )
  );

  Widget _getErrorContent() {
    return SingleChildScrollView(
      physics: AlwaysScrollableScrollPhysics(),
      child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Padding(padding: EdgeInsets.fromLTRB(0, 20, 0, 0)),
                Text(
                    'Ups! Beim Laden der Daten ist leider ein Fehler aufgetreten.\nBist du mit dem Internet verbunden?\nProbiere es ansonsten bitte später nochmal.',
                    textAlign: TextAlign.center
                ),
                IconButton(
                  icon: Icon(Icons.refresh_outlined, size: 30, color: Colors.black),
                  tooltip: 'Refresh',
                  onPressed: _refresh,
                ),
              ]
          ),
    );
  }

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
          sortSelectedFacultyRoomsFirst(state.buildings);
          _freeRoomsItems = state.buildings; //locale speicherung der rooms
          return _getLoadedBuildingsContent();
        } else if (state is RoomFinderLoadingError) {
          _refreshCompleter.complete();
          _refreshCompleter = Completer();
          return _getErrorContent();
        }
        _refreshCompleter.complete();
        _refreshCompleter = Completer();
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
          sortSelectedFacultyRoomsFirst(state.buildings);
          _freeRoomsItems = state.buildings; //locale speicherung der rooms
          return _getLoadedBuildingsContent();
        } else if (state is RoomFinderLoadingError) {
          return _getErrorContent();
        }
        return _getErrorContent();
      },
    );
  }

  Widget _getLoadedBuildingsContent() {
    return ListView.builder(
      primary: false,
      shrinkWrap: true,
      itemCount: _searching ? _searchedFreeRooms.length : _freeRoomsItems.length,
      itemBuilder: (BuildContext context, int index) => OverviewItemWidget(
        _searching ? _searchedFreeRooms[index] : _freeRoomsItems[index],
      ),
    );
  }

  void _showDeactivateMessageDialog(BuildContext context) {
    String message =
        "Auf Grund der aktuellen Corona Situation stehen die Lernräume derzeit nicht zur Verfügung. "
        "Ihr könnt die Lernraumsuche trotzdem schonmal ausprobieren, um euch einen Überblick zu verschaffen.";

    showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Lernraumsuche zurzeit deaktiviert"),
          content: Text(message),
          actions: <Widget>[
            TextButton(
              child: Text(
                'Zurück',
                style: TextStyle(color: Theme.of(context).primaryColor),
                semanticsLabel: "Zurück",
              ),
              onPressed: () {
                Navigator.of(context).pushNamedAndRemoveUntil(HomeScreen.routeName, (Route<dynamic> route) => false);
              },
            ),
            TextButton(
                child: Text(
                  'Lernraumsuche testen',
                  style: TextStyle(color: Theme.of(context).primaryColor),
                  semanticsLabel: "Lernraumsuche testen",
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                }
            )
          ],
        );
      }
    );

  }
}
