import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/location/location_bloc.dart';
import 'package:oth_app/blocs/location/location_state.dart';
import 'package:oth_app/blocs/meta/meta_bloc.dart';
import 'package:oth_app/blocs/meta/meta_state.dart';
import 'package:oth_app/models/roomfinder/campus.dart';
import 'package:oth_app/models/roomfinder/building.dart';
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

class _RoomFinderNearestRoomsScreenState
    extends State<RoomFinderNearestRoomsScreen> {
  Campus campus;
  List<Equipment> _equipments;
  double latitude, longitude;
  // start at floor zero
  int currentFloor = 0;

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
    // get nearest 5 rooms
    Building nearestBuilding =
        //campus.getNearestFreeRooms(latitude, longitude, currentFloor, 5);
        Building.fromJson({
      "letter": "K",
      "faculties": ["IM"],
      "rooms": [
        {
          "name": "K005",
          "longName": "K005 (Hörsaal - 73(20) - IM)",
          "type": "Hoersaal",
          "equipment": [],
          "times": [
            {"start": "start", "end": "10:00"},
            {"start": "13:15", "end": "13:45"}
          ],
          "floor": 0
        },
        {
          "name": "K016",
          "longName": "K016 (Hörsaal - 75(19) - IM)",
          "type": "Hoersaal",
          "equipment": [],
          "times": [
            {"start": "start", "end": "10:00"},
            {"start": "13:15", "end": "13:45"}
          ],
          "floor": 0
        },
        {
          "name": "K017",
          "longName": "K017 (Hörsaal - 77(21) - IM)",
          "type": "Hoersaal",
          "equipment": [],
          "times": [
            {"start": "start", "end": "10:00"},
            {"start": "13:15", "end": "13:45"}
          ],
          "floor": 0
        },
        {
          "name": "K015",
          "longName": "K015 (Hörsaal - 72(19) - IM)",
          "type": "Hoersaal",
          "equipment": [],
          "times": [
            {"start": "start", "end": "08:15"},
            {"start": "13:15", "end": "13:45"}
          ],
          "floor": 0
        },
        {
          "name": "K018",
          "longName": "K018 (Hörsaal - 75(19) - IM)",
          "type": "Hoersaal",
          "equipment": [],
          "times": [
            {"start": "start", "end": "08:15"},
            {"start": "13:15", "end": "14:30"}
          ],
          "floor": 0
        }
      ],
      "plans": [
        {
          "floor": 2,
          "plan":
              "https://www.oth-regensburg.de/fileadmin/media/lageplaene/Galgenbergstr_32_K_OG2.pdf"
        },
        {
          "floor": 1,
          "plan":
              "https://www.oth-regensburg.de/fileadmin/media/lageplaene/Galgenbergstr_32_K_OG1.pdf"
        },
        {
          "floor": 0,
          "plan":
              "https://www.oth-regensburg.de/fileadmin/media/lageplaene/Galgenbergstr_32_K_EG_.pdf"
        }
      ]
    });

    // get number of needed buttons
    List<int> floors = nearestBuilding.getFloors();

    // prevent app from crashing when no lat/long params from backend are retrieved
    floors ??= [0, 0];

    List<Room> nearestFreeRooms = nearestBuilding.rooms;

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
          _nearestRoomItemListView(nearestFreeRooms)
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
              room: room, equipments: _equipments, planUrl: planUrl);
        },
      );
}
