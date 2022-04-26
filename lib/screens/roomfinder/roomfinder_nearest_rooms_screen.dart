import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/location/location_bloc.dart';
import 'package:oth_app/blocs/location/location_state.dart';
import 'package:oth_app/blocs/meta/meta_bloc.dart';
import 'package:oth_app/blocs/meta/meta_state.dart';
import 'package:oth_app/models/roomfinder/campus.dart';
import 'package:oth_app/models/roomfinder/equipment.dart';
import 'package:oth_app/models/roomfinder/room.dart';
import 'package:oth_app/widgets/roomfinder/room_item_widget.dart';

class RoomFinderNearestRoomsScreen extends StatefulWidget {
  static const routeName = '/roomfinder_nearest_rooms_screen';

  const RoomFinderNearestRoomsScreen({Key key}) : super(key: key);

  @override
  State<RoomFinderNearestRoomsScreen> createState() =>
      _RoomFinderNearestRoomsScreenState();
}

// todo pass campus
class _RoomFinderNearestRoomsScreenState
    extends State<RoomFinderNearestRoomsScreen> {
  Campus campus;
  List<Equipment> _equipments;

  @override
  Widget build(BuildContext context) {
    campus = ModalRoute.of(context).settings.arguments;

    // todo: error handling
    MetaDataState metaDataState = BlocProvider.of<MetaDataBloc>(context).state;
    if (metaDataState is MetaDataLoaded) {
      _equipments = metaDataState.metaData.equipments;
    }

    return BlocBuilder(
        bloc: BlocProvider.of<LocationBloc>(context),
        builder: (BuildContext context, LocationState state) {
          if (state is LocationUninitialized) {
            return _getLocationUninitializedContent();
          } else if (state is LocationLoading) {
            return _getLocationLoadingContent();
          } else if (state is LocationLoaded) {
            double latitude = state.latitude;
            double longitude = state.longitude;
            double altitude = state.altitude;
            return _getLocationLoadedContent(latitude, longitude, altitude);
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

  Widget _getLocationLoadingContent() => Scaffold(
        appBar: _appBar(),
        body: const Center(
          child: Text('Standortdaten werden geladen...'),
        ),
      );

  Widget _getLocationLoadedContent(
      double latitude, double longitude, double altitude) {
    // todo: mocked until data from backend is retrieved
    /* List<Room> nearestRooms = campus
        .getNearestBuilding(latitude, longitude)
        .getNearestRooms(latitude, longitude, altitude); */
    List<Room> nearestRooms = [
      campus.buildings[0].rooms[0],
      campus.buildings[0].rooms[1],
      campus.buildings[0].rooms[2],
      campus.buildings[0].rooms[3]
    ];
    return Scaffold(
      appBar: _appBar(),
      body: ListView(
        primary: true,
        children: [
          Container(
              padding: const EdgeInsets.only(top: 10),
              alignment: Alignment.center,
              child: Text(
                  'latitude: $latitude, longitude: $longitude, altitude: $altitude')),
          _nearestRoomItemListView(nearestRooms)
        ],
      ),
    );
  }

  // todo: test on hardware
  Widget _getLocationLoadingErrorContent() => Scaffold(
        appBar: _appBar(),
        body: const Center(
          child: Text(
              'Ein Fehler ist bei der Standortabfrage aufgetreten.\nBitte überprüfe, ob GPS aktiviert ist!'),
        ),
      );

  AppBar _appBar() =>
      AppBar(title: const Text('näheste Räume'), centerTitle: true);

  ListView _nearestRoomItemListView(List<Room> nearestRooms) =>
      ListView.builder(
        primary: false,
        shrinkWrap: true,
        itemCount: nearestRooms.length,
        itemBuilder: (BuildContext context, int index) {
          Room room = nearestRooms[index];
          var planUrl = 'Test123';
          return RoomItemWidget(
              room: room, equipments: _equipments, planUrl: planUrl);
        },
      );
}
