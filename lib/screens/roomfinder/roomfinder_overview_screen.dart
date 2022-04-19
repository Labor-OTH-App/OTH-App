import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/meta/meta_bloc.dart';
import 'package:oth_app/blocs/meta/meta_state.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_bloc.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_event.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_state.dart';
import 'package:oth_app/models/pdf_screen_arguments.dart';
import 'package:oth_app/models/roomfinder/building.dart';
import 'package:oth_app/models/roomfinder/campus.dart';
import 'package:oth_app/models/roomfinder/campus.dart';
import 'package:oth_app/models/roomfinder/equipment.dart';
import 'package:oth_app/screens/pdf_from_url_screen.dart';
import 'package:oth_app/services/location_service.dart';
import 'package:oth_app/widgets/loading_indicator.dart';
import 'package:oth_app/widgets/roomfinder/freerooms_filter.dart';
import 'package:oth_app/widgets/roomfinder/nearest_room_item_widget.dart';
import 'package:oth_app/widgets/roomfinder/overview_item_widget.dart';
import 'package:provider/provider.dart';
import 'package:oth_app/providers/config.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class RoomFinderOverviewScreen extends StatefulWidget {
  static const routeName = "/roomfinder_overview_screen";
  const RoomFinderOverviewScreen({Key key}) : super(key: key);

  @override
  State<RoomFinderOverviewScreen> createState() =>
      _RoomFinderOverviewScreenState();
}

class _RoomFinderOverviewScreenState extends State<RoomFinderOverviewScreen> {
  AppLocalizations _loc;

  // PDF Url for the campus plan
  static const String campusPlanUrl =
      "https://www.oth-regensburg.de/fileadmin/user_upload/OTH_Regensburg_Gebaeudeuebersicht_2019.pdf";

  static NearestRoomItemWidget nearestRoomItemWidget = NearestRoomItemWidget();

  Completer<void> _refreshCompleter;
  List<Building> _freeRoomsItems = List<Building>.empty(growable: true);
  List<Building>
      _searchedFreeRooms; // go through all freeRoomsItems and their rooms to find filtered rooms
  final bool _searching = false; // true, wenn Eingabe vorhanden

  List<Equipment> _equipmentFilter;
  List<String> _roomTypeFilter;
  final LocationService _locationService = LocationService();
  final Campus _campus = Campus();

  @override
  void initState() {
    super.initState();
    _refreshCompleter = Completer<void>();
    _locationService.initLocationService();
  }

  // Sorting the Building after your selected Faculty (e.x. first all Faculty 'IM' instead of the Building Letter)
  void sortSelectedFacultyRoomsFirst(List<Building> buildingList) {
    var config = Provider.of<Config>(context, listen: false);
    String selectedFaculty = config.getSelectedFaculty();
    buildingList.sort((a, b) {
      bool buildingOne = a.faculties.contains(selectedFaculty) ? true : false;
      bool buildingTwo = b.faculties.contains(selectedFaculty) ? true : false;
      // Compare if one of the instances contains the selectedFaculty
      if (buildingOne && buildingTwo) {
        return -1;
      } else if (buildingTwo == true) {
        return 1;
      }
      return -1;
    });
  }

  Future _refresh() async {
    BlocProvider.of<RoomFinderBloc>(context).add(const UpdateRoomFinder());
    return _refreshCompleter.future;
  }

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_loc.roomfinder_overview_title.toUpperCase()),
        actions: <Widget>[
          IconButton(
              icon: const Icon(Icons.map),
              onPressed: () => Navigator.pushNamed(
                    context,
                    PdfFromUrlScreen.routeName,
                    arguments: PdfScreenArguments(
                      title: _loc.roomfinder_overview_pdf_title,
                      pdfUrl: campusPlanUrl,
                      errorMessage: _loc.roomfinder_overview_pdf_error,
                    ),
                  ))
        ],
        centerTitle: true,
      ),
      body: BlocBuilder(
        bloc: BlocProvider.of<MetaDataBloc>(context),
        builder: (BuildContext context, MetaDataState state) {
          if (state is MetaDataUninitialized) {
            return _getLoadingContent();
          } else if (state is MetaDataLoading) {
            return _getLoadingContent();
          } else if (state is MetaDataLoaded) {
            _equipmentFilter = state.metaData.equipments;
            _roomTypeFilter = state.metaData.roomTypes;
            return _getLoadedContent();
          } else if (state is MetaDataLoadingError) {
            return _getErrorContent();
          } else {
            return _getErrorContent();
          }
        },
      ),
    );
  }

  // callback fct for updating nearest room card when search button is clicked
  Future<void> onSearchClicked() async {
    return nearestRoomItemWidget.updateNearestRooms(_campus);
  }

  Widget _getLoadedContent() {
    return RefreshIndicator(
      color: Theme.of(context).primaryColor,
      child: Column(
        children: <Widget>[
          FreeRoomsFilter(
            equipmentFilter: _equipmentFilter,
            roomTypeFilter: _roomTypeFilter,
            onSearchClicked: onSearchClicked,
          ),
          //get from here all filter infos, give filter var
          Expanded(
            child: _freeRoomsItemsListView(),
          ),
        ],
      ),
      onRefresh: _refresh,
    );
  }

  Widget _getLoadingContent() => Center(
          child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          LoadingIndicator(context).get(),
          const SizedBox(height: 8.0),
          Text(
            _loc.roomfinder_overview_loading,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 20),
          ),
        ],
      ));

  Widget _getErrorContent() {
    return RefreshIndicator(
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 20, 10, 0),
              child: Center(
                child: Text(
                  _loc.roomfinder_overview_error,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            CircleAvatar(
              radius: 28,
              backgroundColor: Color(int.parse("0xffcfd1d1")),
              child: IconButton(
                icon: const Icon(Icons.refresh_outlined,
                    size: 30, color: Colors.black),
                tooltip: _loc.roomfinder_overview_refresh,
                onPressed: _refresh,
              ),
            )
          ]),
        ),
        onRefresh: _refresh);
  }

  Widget _freeRoomsItemsListView() {
    return BlocConsumer(
      bloc: BlocProvider.of<RoomFinderBloc>(context),
      builder: buildUiOnState,
      listener: buildUiOnState,
    );
  }

  Widget buildUiOnState(BuildContext context, RoomFinderState state) {
    if (state is RoomFinderUninitialized) {
      _refreshCompleter.complete();
      _refreshCompleter = Completer();
      return _getLoadingContent();
    } else if (state is RoomFinderLoading) {
      _refreshCompleter.complete();
      _refreshCompleter = Completer();
      return _getLoadingContent();
    } else if (state is RoomFinderLoaded) {
      _refreshCompleter.complete();
      _refreshCompleter = Completer();
      // init campus with retrieved rooms
      _campus.initCampus(state.buildings);
      // init campus with retrieved rooms
      _campus.initCampus(state.buildings);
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
  }

  // returns card for nearest rooms followed by cards for all buildings
  Widget _getLoadedBuildingsContent() {
    return ListView(
      children: [
        // nearestRoomItemWidget
        OverviewItemWidget(building: null, campus: _campus),
        ListView.builder(
          primary: false,
          shrinkWrap: true,
          itemCount:
              _searching ? _searchedFreeRooms.length : _freeRoomsItems.length,
          itemBuilder: (BuildContext context, int index) => OverviewItemWidget(
            building: (_searching
                ? _searchedFreeRooms[index]
                : _freeRoomsItems[index]),
            campus: _campus,
          ),
        )
      ],
    );
  }
}
