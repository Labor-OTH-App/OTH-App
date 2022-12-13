import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/location/location_bloc.dart';
import 'package:oth_app/blocs/location/location_state.dart';
import 'package:oth_app/blocs/meta/meta_bloc.dart';
import 'package:oth_app/blocs/meta/meta_state.dart';
import 'package:oth_app/models/roomfinder/building.dart';
import 'package:oth_app/models/roomfinder/equipment.dart';
import 'package:oth_app/models/roomfinder/room.dart';
import 'package:oth_app/widgets/roomfinder/room_item_widget.dart';

import '../../blocs/location/location_event.dart';
import '../../blocs/roomfinder/nearestroomfinder_bloc.dart';
import '../../blocs/roomfinder/nearestroomfinder_event.dart';
import '../../blocs/roomfinder/nearestroomfinder_state.dart';
import '../../widgets/loading_indicator.dart';

class RoomFinderNearestRoomsScreen extends StatefulWidget {
  static const routeName = '/roomfinder_nearest_rooms_screen';
  const RoomFinderNearestRoomsScreen({Key key}) : super(key: key);

  @override
  State<RoomFinderNearestRoomsScreen> createState() =>
      _RoomFinderNearestRoomsScreenState();
}

class _RoomFinderNearestRoomsScreenState
    extends State<RoomFinderNearestRoomsScreen> {
  Completer<void> _refreshCompleter;

  List<Room> _nearestFreeRoomsItems = List<Room>.empty(growable: true);
  List<int> _floors = List<int>.empty(growable: true);
  double _latitude, _longitude;

  List<Equipment> _equipments;
  // start at floor zero
  int currentFloor = 0;

  @override
  void initState() {
    super.initState();
    _refreshCompleter = Completer<void>();
  }

  Future _refresh() async {
    BlocProvider.of<LocationBloc>(context).add(GetLocation());
    return _refreshCompleter.future;
  }

  @override
  Widget build(BuildContext context) {
    MetaDataState metaDataState = BlocProvider.of<MetaDataBloc>(context).state;
    if (metaDataState is MetaDataLoaded) {
      _equipments = metaDataState.metaData.equipments;
    } else {
      // this screen is not accessable without internet connection
      _equipments = [];
    }

    return BlocBuilder(
        bloc: BlocProvider.of<LocationBloc>(context),
        builder: (BuildContext context, LocationState state) {
          if (state is LocationUninitialized) {
            return _getLocationUninitializedContent();
          } else if (state is LocationLoading) {
            return _getLocationLoadingContent();
          } else if (state is LocationLoaded) {
            _latitude = state.latitude;
            _longitude = state.longitude;
            return _getLocationLoadedContent();
          } else {
            return _getLocationLoadingErrorContent();
          }
        });
  }

  Widget _getLocationUninitializedContent() => Scaffold(
        appBar: _appBar(),
        body: const Center(
          child: Text(
              'Standort noch nicht aktiviert oder noch keine Erlaubnis auf Zugriff erteilt'),
        ),
      );

  Widget _getLocationLoadingContent() {
    return Scaffold(
      appBar: _appBar(),
      body: const Center(
        child: Text('Standortdaten werden geladen...'),
      ),
    );
  }

  Widget _getLocationLoadedContent() {
    BlocProvider.of<NearestRoomFinderBloc>(context).add(UpdateNearestRoomFinder(
        date: null,
        latitude: _latitude,
        longitude: _longitude,
        floor: currentFloor,
        numberOfRooms: 5));

    return Scaffold(
      appBar: _appBar(),
      body: RefreshIndicator(
        color: Theme.of(context).primaryColor,
        child: ListView(
          primary: true,
          children: [_nearestRoomItemListView()],
        ),
        onRefresh: _refresh,
      ),
    );
  }

  Widget _buildSlider(List<int> floors, double sliderWidth) {
    return SizedBox(
        width: sliderWidth,
        child: Slider(
          min: floors[0].toDouble(),
          max: floors[floors.length - 1].toDouble(),
          value: currentFloor.toDouble(),
          divisions: floors.length - 1,
          label: floorLabel(),
          onChanged: (value) {
            setState(() {
              currentFloor = value.toInt();
              BlocProvider.of<NearestRoomFinderBloc>(context).add(
                  UpdateNearestRoomFinder(
                      date: null,
                      latitude: _latitude,
                      longitude: _longitude,
                      floor: currentFloor,
                      numberOfRooms: 5));
            });
          },
        ));
  }

  String floorLabel() {
    switch (currentFloor) {
      case -2:
        return 'UG 2';
        break;
      case -1:
        return 'UG 1';
        break;
      case 0:
        return 'EG';
        break;
      case 1:
        return 'OG 1';
        break;
      case 2:
        return 'OG 2';
        break;
      case 3:
        return 'OG 3';
        break;
      default:
        return '';
    }
  }

  Widget _getLocationLoadingErrorContent() => Scaffold(
        appBar: _appBar(),
        body: const Center(
          child: Text(
              'Ein Fehler ist bei der Standortabfrage aufgetreten.\nBitte überprüfe, ob GPS aktiviert ist!'),
        ),
      );

  AppBar _appBar() =>
      AppBar(title: const Text('näheste Räume'), centerTitle: true);

  Widget _nearestRoomItemListView() {
    return BlocConsumer(
      bloc: BlocProvider.of<NearestRoomFinderBloc>(context),
      builder: buildUiOnState,
      listener: buildUiOnState,
    );
  }

  Widget buildUiOnState(BuildContext context, NearestRoomFinderState state) {
    if (state is NearestRoomFinderUninitialized) {
      _refreshCompleter.complete();
      _refreshCompleter = Completer();
      return _getLoadingContent();
    } else if (state is NearestRoomFinderLoading) {
      _refreshCompleter.complete();
      _refreshCompleter = Completer();
      return _getLoadingContent();
    } else if (state is NearestRoomFinderLoaded) {
      _refreshCompleter.complete();
      _refreshCompleter = Completer();

      Building nearestBuilding = state.building;
      // get number of needed buttons
      _floors = nearestBuilding.getFloors();
      // prevent app from crashing
      _floors ??= [0, 0];
      _nearestFreeRoomsItems =
          nearestBuilding.rooms; //locale speicherung der rooms
      return _getLoadedRoomsContent();
    } else if (state is NearestRoomFinderLoadingError) {
      _refreshCompleter.complete();
      _refreshCompleter = Completer();
      return _getErrorContent();
    }
    _refreshCompleter.complete();
    _refreshCompleter = Completer();
    return _getErrorContent();
  }

  Widget _getLoadingContent() => Center(
          child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          LoadingIndicator(context).get(),
          const SizedBox(height: 8.0),
          const Text(
            "Daten werden geladen..",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20),
          ),
        ],
      ));

  Widget _getErrorContent() {
    return RefreshIndicator(
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(10, 20, 10, 0),
              child: Center(
                child: Text(
                    'Ups! Beim Laden der Daten ist leider ein Fehler aufgetreten.\nIst dein Standort zu weit entfernt oder bist du nicht mit dem Internet verbunden?\nProbiere es bitte später nochmal.',
                    textAlign: TextAlign.center),
              ),
            ),
            CircleAvatar(
              radius: 28,
              backgroundColor: Color(int.parse("0xffcfd1d1")),
              child: IconButton(
                icon: const Icon(Icons.refresh_outlined,
                    size: 30, color: Colors.black),
                tooltip: 'Refresh',
                onPressed: _refresh,
              ),
            )
          ]),
        ),
        onRefresh: _refresh);
  }

  // returns card for nearest rooms followed by cards for all buildings
  Widget _getLoadedRoomsContent() {
    return Column(
      children: [
        // build slider only if there is more than 1 floor
        _floors.length > 1
            ? SizedBox(
                width: MediaQuery.of(context).size.width,
                child: Padding(
                    padding: const EdgeInsets.only(
                        left: 10, right: 10, top: 0, bottom: 0),
                    child: Card(
                        elevation: 5,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(Radius.circular(8)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(left: 10),
                              child: Text('Stockwerk: ',
                                  style: TextStyle(fontSize: 20)),
                            ),
                            _buildSlider(_floors,
                                (MediaQuery.of(context).size.width * 0.6))
                          ],
                        ))))
            : const SizedBox(),
        ListView.builder(
          primary: false,
          shrinkWrap: true,
          itemCount: _nearestFreeRoomsItems.length,
          itemBuilder: (BuildContext context, int index) {
            Room room = _nearestFreeRoomsItems[index];
            //TODO:
            var planUrl = 'Test123';
            return RoomItemWidget(
                room: room, equipments: _equipments, planUrl: planUrl);
          },
        )
      ],
    );
  }
}
