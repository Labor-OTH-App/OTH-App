import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_bloc.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_building_bloc.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_building_event.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_building_state.dart';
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
  Building _buildings;
  List<Equipment> _equipments;

  int _currentFloor = 0; // start at floor zero
  List<Room> _selectedRooms;

  bool _sliderActive = false;

  void _initializeRooms() {
    BlocProvider.of<RoomFinderBuildingBloc>(context).add(
      InitRoomFinderBuilding(
        building: _buildings,
      ),
    );
  }

  void _updateCurrentFloor(int floor) {
    _currentFloor = floor;

    BlocProvider.of<RoomFinderBuildingBloc>(context).add(
      UpdateRoomFinderBuilding(
        building: _buildings,
        currentFloor: _currentFloor,
        floorSelectionActive: _sliderActive,
      ),
    );
  }

  void _updateSliderActive(bool active) {
    _sliderActive = active;

    BlocProvider.of<RoomFinderBuildingBloc>(context).add(
      UpdateRoomFinderBuilding(
        building: _buildings,
        currentFloor: _currentFloor,
        floorSelectionActive: _sliderActive,
      ),
    );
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
                        floors: _buildings.getFloors(),
                        // Consider text field and subtract paddings
                        widgetWidth: MediaQuery.of(context).size.width * 0.65,
                        currentFloor: _currentFloor,
                        sliderActive: _sliderActive,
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
          _buildings.letter.length > 1
              ? _buildings.letter
              : '${_buildings.letter} ${_loc.roomfinder_detail_rooms_building}',
        ),
        centerTitle: true,
      );

  Widget _roomItemsListView() => ListView.builder(
        primary: false,
        shrinkWrap: true,
        itemCount: _selectedRooms.length,
        itemBuilder: (context, index) {
          final room = _selectedRooms[index];
          return RoomItemWidget(room: room, equipments: _equipments);
        },
      );

  Widget buildUiOnState(BuildContext context, RoomFinderBuildingState state) {
    return BlocBuilder(
      bloc: BlocProvider.of<RoomFinderBuildingBloc>(context),
      builder: (context, state) {
        if (state is RoomFinderBuildingUninitialized) {
          _initializeRooms();
          return _getLoadingContent();
        } else if (state is RoomFinderBuildingLoading) {
          return _getLoadingContent();
        } else if (state is RoomFinderBuildingLoaded) {
          _selectedRooms = state.selectedRooms;
          return _getLoadedContent();
        } else if (state is RoomFinderBuildingLoadingError) {
          return _getErrorContent();
        }
        return _getErrorContent();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);
    _buildings = ModalRoute.of(context).settings.arguments;

    final roomFinderState = BlocProvider.of<RoomFinderBloc>(context).state;
    if (roomFinderState is RoomFinderLoaded) {
      _equipments = roomFinderState.roomfinderData.equipments;
    } else {
      _equipments = [];
    }

    if (BlocProvider.of<RoomFinderBuildingBloc>(context).state
        is! RoomFinderBuildingUninitialized) {
      _initializeRooms();
    }

    return BlocConsumer(
      bloc: BlocProvider.of<RoomFinderBuildingBloc>(context),
      builder: buildUiOnState,
      listener: buildUiOnState,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Building>('buildings', _buildings))
      ..add(IntProperty('currentFloor', _currentFloor))
      ..add(IterableProperty<Room>('selectedRooms', _selectedRooms))
      ..add(DiagnosticsProperty<bool>('sliderActive', _sliderActive));
  }
}
