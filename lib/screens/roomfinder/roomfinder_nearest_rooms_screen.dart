import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/location/location_bloc.dart';
import 'package:oth_app/blocs/location/location_state.dart';
import 'package:oth_app/blocs/meta/meta_bloc.dart';
import 'package:oth_app/blocs/meta/meta_state.dart';
import 'package:oth_app/models/roomfinder/building.dart';
import 'package:oth_app/models/roomfinder/campus.dart';
import 'package:oth_app/models/roomfinder/equipment.dart';
import 'package:oth_app/models/roomfinder/room.dart';
import 'package:oth_app/models/roomfinder/time.dart';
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
  final List<Room> _rooms = [
    Room('K001', 'K001', 'Hoersaal', [], [RoomTime('start', 'end')], 0,
        49.002326, 12.096792, 0, '_urWalkingName'),
    Room('K002', 'K002', 'Hoersaal', [], [RoomTime('start', 'end')], 0,
        49.002394, 12.096784, 0, '_urWalkingName'),
    Room('K003', 'K003', 'Hoersaal', [], [RoomTime('start', 'end')], 0,
        49.002468, 12.096808, 0, '_urWalkingName'),
    Room('K004', 'K004', 'Hoersaal', [], [RoomTime('start', 'end')], 0,
        49.002497, 12.096686, 0, '_urWalkingName'),
    Room('K005', 'K005', 'Hoersaal', [], [RoomTime('start', 'end')], 0,
        49.002465, 12.097010, 0, '_urWalkingName'),
    Room('K006', 'K006', 'Hoersaal', [], [RoomTime('start', 'end')], 0,
        49.002640, 12.097739, 0, '_urWalkingName'),
    Room('K007', 'K007', 'Hoersaal', [], [RoomTime('start', 'end')], 0,
        49.002625, 12.097787, 0, '_urWalkingName'),
    Room('K008', 'K008', 'Hoersaal', [], [RoomTime('start', 'end')], 0,
        49.002571, 12.097826, 0, '_urWalkingName'),
    Room('K009', 'K009', 'Hoersaal', [], [RoomTime('start', 'end')], 0,
        49.002460, 12.097713, 0, '_urWalkingName'),
    Room('K010', 'K010', 'Hoersaal', [], [RoomTime('start', 'end')], 0,
        49.002440, 12.097668, 0, '_urWalkingName'),
    Room('K013', 'K013', 'Hoersaal', [], [RoomTime('start', 'end')], 0,
        49.002305, 12.097805, 0, '_urWalkingName'),
    Room('K014', 'K014', 'Hoersaal', [], [RoomTime('start', 'end')], 0,
        49.002311, 12.097740, 0, '_urWalkingName'),
    Room('K015', 'K015', 'Hoersaal', [], [RoomTime('start', 'end')], 0,
        49.002323, 12.097368, 0, '_urWalkingName'),
    Room('K016', 'K016', 'Hoersaal', [], [RoomTime('start', 'end')], 0,
        49.002326, 12.097129, 0, '_urWalkingName'),
    Room('K017', 'K017', 'Hoersaal', [], [RoomTime('start', 'end')], 0,
        49.002373, 12.096797, 0, '_urWalkingName'),
    Room('K018', 'K018', 'Hoersaal', [], [RoomTime('start', 'end')], 0,
        49.002367, 12.096804, 0, '_urWalkingName')
  ];

  @override
  Widget build(BuildContext context) {
    campus = ModalRoute.of(context).settings.arguments;

    MetaDataState metaDataState = BlocProvider.of<MetaDataBloc>(context).state;
    if (metaDataState is MetaDataLoaded) {
      _equipments = metaDataState.metaData.equipments;
    } else {
      // todo: error handling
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
    // middle of k building
    //49.002465, 12.097530
    Building mockK = Building([], 'My_K', _rooms, [], 49.002465, 12.097530);
    campus.addBuilding(mockK);

    List<Room> nearestRooms =
        campus.getNearestRooms(latitude, longitude, altitude, 5);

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
