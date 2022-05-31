import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/location/location_bloc.dart';
import 'package:oth_app/blocs/location/location_event.dart';
import 'package:oth_app/blocs/location/location_state.dart';
import 'package:oth_app/blocs/meta/meta_bloc.dart';
import 'package:oth_app/blocs/meta/meta_state.dart';
import 'package:oth_app/models/roomfinder/building.dart';
import 'package:oth_app/models/roomfinder/campus.dart';
import 'package:oth_app/models/roomfinder/equipment.dart';
import 'package:oth_app/models/roomfinder/room.dart';
import 'package:oth_app/models/roomfinder/time.dart';
import 'package:oth_app/services/location_service.dart';
import 'package:oth_app/widgets/roomfinder/room_item_widget.dart';

class RoomFinderNearestRoomsScreen extends StatefulWidget {
  static const routeName = '/roomfinder_nearest_rooms_screen';

  const RoomFinderNearestRoomsScreen({Key key}) : super(key: key);

  @override
  State<RoomFinderNearestRoomsScreen> createState() =>
      _RoomFinderNearestRoomsScreenState();
}

class _RoomFinderNearestRoomsScreenState
    extends State<RoomFinderNearestRoomsScreen> {
  Campus campus;
  List<Equipment> _equipments;
  double latitude, longitude;
  // start at floor zero
  int currentFloor = 0;
  final List<Room> _rooms = [
    Room('K001', 'K001', 'Hoersaal', [], [RoomTime('start', 'end')], 0,
        49.00228, 12.096973, '%5B50,1,othInformatikMathematik%5D'),
    Room('K002', 'K002', 'Hoersaal', [], [RoomTime('start', 'end')], 0,
        49.00258, 12.09695, '%5B51,1,othInformatikMathematik%5D'),
    Room('K003', 'K003', 'Hoersaal', [], [RoomTime('start', 'end')], 0,
        49.00258, 12.09715, '%5B52,1,othInformatikMathematik%5D'),
    Room('K004', 'K004', 'Hoersaal', [], [RoomTime('start', 'end')], 0,
        49.00259, 12.09735, '%5B61,1,othInformatikMathematik%5D'),
    Room('K005', 'K005', 'Hoersaal', [], [RoomTime('start', 'end')], 0,
        49.00259, 12.09750, '%5B53,1,othInformatikMathematik%5D'),
    Room('K006', 'K006', 'Hoersaal', [], [RoomTime('start', 'end')], 0,
        49.00261, 12.09769, '%5B62,1,othInformatikMathematik%5D'),
    Room('K007', 'K007', 'Hoersaal', [], [RoomTime('start', 'end')], 0,
        49.00261, 12.09787, '%5B63,1,othInformatikMathematik%5D'),
    Room('K008', 'K008', 'Hoersaal', [], [RoomTime('start', 'end')], 0,
        49.00261, 12.09805, '%5B54,1,othInformatikMathematik%5D'),
    Room('K009', 'K009', 'Hoersaal', [], [RoomTime('start', 'end')], 0,
        49.00258, 12.09807, '%5B64,1,othInformatikMathematik%5D'),
    Room('K010', 'K010', 'Hoersaal', [], [RoomTime('start', 'end')], 0,
        49.00243, 12.09907, '%5B65,1,othInformatikMathematik%5D'),
    Room('K013', 'K013', 'Hoersaal', [], [RoomTime('start', 'end')], 0,
        49.00225, 12.09807, '%5B55,1,othInformatikMathematik%5D'),
    Room('K014', 'K014', 'Hoersaal', [], [RoomTime('start', 'end')], 0,
        49.00225, 12.09795, '%5B56,1,othInformatikMathematik%5D'),
    Room('K015', 'K015', 'Hoersaal', [], [RoomTime('start', 'end')], 0,
        49.002245, 12.09767, '%5B57,1,othInformatikMathematik%5D'),
    Room('K016', 'K016', 'Hoersaal', [], [RoomTime('start', 'end')], 0,
        49.002245, 12.09755, '%5B58,1,othInformatikMathematik%5D'),
    Room('K017', 'K017', 'Hoersaal', [], [RoomTime('start', 'end')], 0,
        49.00225, 12.09735, '%5B59,1,othInformatikMathematik%5D'),
    Room('K018', 'K018', 'Hoersaal', [], [RoomTime('start', 'end')], 0,
        49.002245, 12.0971, '%5B60,1,othInformatikMathematik%5D'),
    Room('K101', 'K101', 'Hoersaal', [], [RoomTime('start', 'end')], 1,
        49.00224, 12.097695, '%5B60,1,othInformatikMathematik%5D'),
    Room('K104', 'K104', 'Hoersaal', [], [RoomTime('start', 'end')], 1,
        49.00243, 12.09695, '%5B60,1,othInformatikMathematik%5D'),
    Room('K116', 'K116', 'Hoersaal', [], [RoomTime('start', 'end')], 1,
        49.00263, 12.09777, '%5B60,1,othInformatikMathematik%5D'),
    Room('K117', 'K117', 'Hoersaal', [], [RoomTime('start', 'end')], 1,
        49.00263, 12.09783, '%5B60,1,othInformatikMathematik%5D'),
    Room('K118', 'K118', 'Hoersaal', [], [RoomTime('start', 'end')], 1,
        49.00263, 12.0979, '%5B60,1,othInformatikMathematik%5D'),
    Room('K120', 'K120', 'Hoersaal', [], [RoomTime('start', 'end')], 1,
        49.00263, 12.09805, '%5B27,2,othInformatikMathematik%5D'),
    Room('K139', 'K139', 'Hoersaal', [], [RoomTime('start', 'end')], 1,
        49.00234, 12.09755, '%5B39,2,othInformatikMathematik%5D'),
    Room('K140', 'K140', 'Hoersaal', [], [RoomTime('start', 'end')], 1,
        49.002245, 12.09755, '%5B38,2,othInformatikMathematik%5D'),
    Room('K142', 'K142', 'Hoersaal', [], [RoomTime('start', 'end')], 1,
        49.002245, 12.09725, '%5B36,2,othInformatikMathematik%5D'),
    Room('K143', 'K143', 'Hoersaal', [], [RoomTime('start', 'end')], 1,
        49.002245, 12.09713, '%5B34,2,othInformatikMathematik%5D'),
    Room('K201', 'K201', 'Hoersaal', [], [RoomTime('start', 'end')], 2,
        49.002245, 12.09696, '%5B44,3,othInformatikMathematik%5D'),
    Room('K203', 'K203', 'Hoersaal', [], [RoomTime('start', 'end')], 2,
        49.002365, 12.096945, '%5B46,3,othInformatikMathematik%5D'),
    Room('K218', 'K218', 'Hoersaal', [], [RoomTime('start', 'end')], 2,
        49.002505, 12.09750, '%5B33,3,othInformatikMathematik%5D'),
    Room('K220', 'K220', 'Hoersaal', [], [RoomTime('start', 'end')], 2,
        49.00261, 12.09775, '%5B31,3,othInformatikMathematik%5D'),
    Room('K221', 'K221', 'Hoersaal', [], [RoomTime('start', 'end')], 2,
        49.00262, 12.09783, '%5B30,3,othInformatikMathematik%5D'),
    Room('K222', 'K222', 'Hoersaal', [], [RoomTime('start', 'end')], 2,
        49.00262, 12.09790, '%5B29,3,othInformatikMathematik%5D'),
    Room('K223', 'K223', 'Hoersaal', [], [RoomTime('start', 'end')], 2,
        49.00262, 12.09805, '%5B28,3,othInformatikMathematik%5D'),
    Room('K238', 'K238', 'Hoersaal', [], [RoomTime('start', 'end')], 2,
        49.002245, 12.09756, '%5B39,3,othInformatikMathematik%5D'),
    Room('K239', 'K239', 'Hoersaal', [], [RoomTime('start', 'end')], 2,
        49.002245, 12.09750, ''),
    Room('K240', 'K240', 'Hoersaal', [], [RoomTime('start', 'end')], 2,
        49.002245, 12.09729, '%5B42,3,othInformatikMathematik%5D'),
    Room('K241', 'K241', 'Hoersaal', [], [RoomTime('start', 'end')], 2,
        49.00225, 12.09717, '%5B43,3,othInformatikMathematik%5D'),
  ];
/* 
  void updateLocation() {
    BlocProvider.of<LocationBloc>(context).add(GetLocation());
    setState(() {});
  } */

  @override
  Widget build(BuildContext context) {
    campus = ModalRoute.of(context).settings.arguments;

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
            latitude = state.latitude;
            longitude = state.longitude;
            return _getLocationLoadedContent(latitude, longitude);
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

  Widget _getLocationLoadedContent(double latitude, double longitude) {
    // todo: mocked until data from backend is retrieved
    // middle of k building
    //49.002465, 12.097530
    Building mockK =
        Building([], 'removeMe', _rooms, [], [0, 1, 2], 49.002465, 12.097530);
    campus.addBuilding(mockK);

    // get number of needed buttons
    List<int> floors = campus.getNearestBuilding(latitude, longitude).floors;

    List<Room> nearestRooms =
        campus.getNearestRooms(latitude, longitude, currentFloor, 5);

    return Scaffold(
      appBar: _appBar(),
      body: ListView(
        primary: true,
        children: [
          SizedBox(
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
                          _buildSlider(
                              floors, (MediaQuery.of(context).size.width * 0.6))
                        ],
                      )))),
          _nearestRoomItemListView(nearestRooms)
        ],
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

  ListView _nearestRoomItemListView(List<Room> nearestRooms) =>
      ListView.builder(
        primary: false,
        shrinkWrap: true,
        itemCount: nearestRooms.length,
        itemBuilder: (BuildContext context, int index) {
          Room room = nearestRooms[index];
          var planUrl = 'Test123';
          return RoomItemWidget(
              room: room,
              equipments: _equipments,
              planUrl: planUrl,
              floor: currentFloor);
        },
      );
}
