import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_bloc.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_event.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_state.dart';
import 'package:oth_app/models/roomfinder/building.dart';
import 'package:oth_app/models/roomfinder/equipment.dart';
import 'package:oth_app/models/roomfinder/room.dart';
import 'package:oth_app/widgets/loading_indicator.dart';
import 'package:oth_app/widgets/roomfinder/floor_selection_slider.dart';
import 'package:oth_app/widgets/roomfinder/room_item_widget.dart';

class RoomFinderDetailRoomsScreen extends StatefulWidget {
  const RoomFinderDetailRoomsScreen({Key key}) : super(key: key);

  static const routeName = '/roomfinder_free_rooms_screen';

  @override
  State<RoomFinderDetailRoomsScreen> createState() =>
      _RoomFinderDetailRoomsScreenState();
}

class _RoomFinderDetailRoomsScreenState
    extends State<RoomFinderDetailRoomsScreen> {
  AppLocalizations _loc;
  Building buildings;
  List<Equipment> _equipments;

  int currentFloor = 0; // start at floor zero
  List<Room> selectedRooms;

  bool sliderActive = false;

  void _updateCurrentFloor(int floor){
    currentFloor = floor;
    _selectRoomsFromCurrentFloor();

    BlocProvider.of<RoomFinderBloc>(context).add(const UpdateRoomFinder(),);
  }

  void _updateSliderActive(bool active){
    sliderActive = active;
    _selectRoomsFromCurrentFloor();
    BlocProvider.of<RoomFinderBloc>(context).add(const UpdateRoomFinder(),);
  }

  void _selectRoomsFromCurrentFloor(){
    if(sliderActive) {
      selectedRooms = buildings.getRoomsOfFloor(currentFloor);
    } else {
      selectedRooms = buildings.rooms;
    }
  }

  Widget _getLoadingContent() => Scaffold(
        appBar: _appBarView(),
        body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            LoadingIndicator(context).get(),
            const SizedBox(height: 8),
            Text(
              _loc.roomfinder_detail_rooms_loading,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20),
            ),
          ],
        ),
      ),
  );

  Widget _getErrorContent() => Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Text(
            _loc.roomfinder_detail_rooms_error,
            textAlign: TextAlign.center,
          ),
        ),
      );

  Widget _getLoadedContent() => Scaffold(
        appBar: _appBarView(),
        body: ListView(
          primary: true,
          children: <Widget>[
            SizedBox(
              width: MediaQuery.of(context).size.width,
              child: Padding(
                padding: const EdgeInsets.only(
                  left: 10,
                  right: 10,
                ),
                child: Card(
                  elevation: 5,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                  ),
                  child: Row(
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.only(left: 10),
                        child: Text(
                          _loc.roomfinder_nearest_rooms_floor,
                          style: const TextStyle(fontSize: 18),
                        ),
                      ),
                      FloorSelectionSlider(
                        floors: buildings.getFloors(),
                        // Consider text field and subtract paddings
                        widgetWidth: MediaQuery.of(context).size.width * 0.65,
                        currentFloor: currentFloor,
                        sliderActive: sliderActive,
                        // pass the callback function to the child widget
                        updateSelectedFloor: _updateCurrentFloor,
                        updateSliderActive: _updateSliderActive,
                      )
                    ],
                  ),
                ),
              ),
            ),
            _roomItemsListView(),
          ],
        ),
      );

  Widget _appBarView() => AppBar(
        // show title without Gebäude if displaying nearest rooms
        title: Text(
          buildings.letter.length > 1
              ? buildings.letter
              : '${buildings.letter} ${_loc.roomfinder_detail_rooms_building}',
        ),
        centerTitle: true,
      );

  Widget _roomItemsListView() => ListView.builder(
        primary: false,
        shrinkWrap: true,
        itemCount: selectedRooms.length,
        itemBuilder: (context, index) {
          final room = selectedRooms[index];
          return RoomItemWidget(room: room, equipments: _equipments);
        },
      );

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);
    buildings = ModalRoute.of(context).settings.arguments;

    _selectRoomsFromCurrentFloor();

    return BlocBuilder(
      bloc: BlocProvider.of<RoomFinderBloc>(context),
      builder: (context, state) {
        if (state is RoomFinderUninitialized) {
          return _getLoadingContent();
        } else if (state is RoomFinderLoading) {
          return _getLoadingContent();
        } else if (state is RoomFinderLoaded) {
          _equipments = state.roomfinderData.equipments;
          return _getLoadedContent();
        } else if (state is RoomFinderLoadingError) {
          return _getErrorContent();
        } else {
          return _getErrorContent();
        }
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties..add(DiagnosticsProperty<Building>('buildings', buildings))
    ..add(IntProperty('currentFloor', currentFloor))
    ..add(IterableProperty<Room>('selectedRooms', selectedRooms))
    ..add(DiagnosticsProperty<bool>('sliderActive', sliderActive));
  }
}
