import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:geolocator/geolocator.dart';
import 'package:oth_app/blocs/roomfinder/nearestroomfinder_bloc.dart';
import 'package:oth_app/blocs/roomfinder/nearestroomfinder_event.dart';
import 'package:oth_app/blocs/roomfinder/nearestroomfinder_state.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_bloc.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_state.dart';
import 'package:oth_app/models/roomfinder/equipment.dart';
import 'package:oth_app/models/roomfinder/room.dart';
import 'package:oth_app/services/location_service.dart';
import 'package:oth_app/widgets/loading_indicator.dart';
import 'package:oth_app/widgets/roomfinder/room_item_widget.dart';

class RoomFinderNearestRoomsScreen extends StatefulWidget {
  const RoomFinderNearestRoomsScreen({Key key}) : super(key: key);

  static const routeName = '/roomfinder_nearest_rooms_screen';

  @override
  State<RoomFinderNearestRoomsScreen> createState() =>
      _RoomFinderNearestRoomsScreenState();
}

class _RoomFinderNearestRoomsScreenState
    extends State<RoomFinderNearestRoomsScreen> {
  AppLocalizations _loc;
  List<Room> _nearestFreeRoomsItems = [];
  List<int> _floors = [];
  Position position;
  double _latitude;
  double _longitude;
  LocationService _locationService;
  PermissionType permission;
  List<Equipment> _equipments;
  int currentFloor = 0; // start at floor zero
  @override
  void initState() {
    unawaited(initLocation());

    super.initState();
  }

  Future<void> _refresh() async {
    await getLocation();
  }

  Future<void> initLocation() async {
    _locationService = LocationService();
    permission = await _locationService.initLocationService();
    if (permission == PermissionType.accepted) {
      await getLocation();
    }
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> getLocation() async {
    position = await _locationService.getLocation();
    _latitude = position.latitude;
    _longitude = position.longitude;
  }

  Widget _getLocationUninitializedContent() => Scaffold(
        appBar: _appBar(),
        body: Center(
          child: Text(
            _loc.roomfinder_nearest_rooms_location_uninitialized_content,
          ),
        ),
      );

  Widget _getLocationLoadingContent() {
    return Scaffold(
      appBar: _appBar(),
      body: Center(
        child: Text(_loc.roomfinder_nearest_rooms_location_loading_content),
      ),
    );
  }

  Widget _getLocationLoadedContent() {
    BlocProvider.of<NearestRoomFinderBloc>(context).add(
      UpdateNearestRoomFinder(
        latitude: _latitude,
        longitude: _longitude,
        floor: currentFloor,
        numberOfRooms: 5,
      ),
    );
    return Scaffold(
      appBar: _appBar(),
      body: RefreshIndicator(
        color: Theme.of(context).primaryColor,
        onRefresh: _refresh,
        child: ListView(
          primary: true,
          children: [_nearestRoomItemListView()],
        ),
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
                latitude: _latitude,
                longitude: _longitude,
                floor: currentFloor,
                numberOfRooms: 5,
              ),
            );
          });
        },
      ),
    );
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
        body: Center(
          child: Text(
            _loc.roomfinder_nearest_rooms_location_loading_error_content,
          ),
        ),
      );

  AppBar _appBar() => AppBar(
        title: Text(_loc.roomfinder_nearest_rooms_title.toUpperCase()),
        centerTitle: true,
      );

  Widget _nearestRoomItemListView() {
    return BlocConsumer(
      bloc: BlocProvider.of<NearestRoomFinderBloc>(context),
      builder: buildUiOnState,
      listener: buildUiOnState,
    );
  }

  Widget buildUiOnState(BuildContext context, NearestRoomFinderState state) {
    if (state is NearestRoomFinderUninitialized) {
      return _getLoadingContent();
    } else if (state is NearestRoomFinderLoading) {
      return _getLoadingContent();
    } else if (state is NearestRoomFinderLoaded) {
      final nearestBuilding = state.building;
      // get number of needed buttons
      _floors = nearestBuilding.getFloors();
      // prevent app from crashing
      _floors ??= [0, 0];
      _nearestFreeRoomsItems =
          nearestBuilding.rooms; //locale speicherung der rooms
      return _getLoadedRoomsContent();
    } else if (state is NearestRoomFinderLoadingError) {
      return _getErrorContent();
    }
    return _getErrorContent();
  }

  Widget _getLoadingContent() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            LoadingIndicator(context).get(),
            const SizedBox(height: 8),
            Text(
              _loc.roomfinder_nearest_rooms_loading_content,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20),
            ),
          ],
        ),
      );

  Widget _getErrorContent() {
    return RefreshIndicator(
      onRefresh: _refresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 20, 10, 0),
              child: Center(
                child: Text(
                  _loc.roomfinder_nearest_rooms_error_content,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            CircleAvatar(
              radius: 28,
              backgroundColor: Color(int.parse('0xffcfd1d1')),
              child: IconButton(
                icon: const Icon(
                  Icons.refresh_outlined,
                  size: 30,
                  color: Colors.black,
                ),
                tooltip: _loc.roomfinder_nearest_rooms_tooltip_refresh,
                onPressed: _refresh,
              ),
            )
          ],
        ),
      ),
    );
  }

  // returns card for nearest rooms followed by cards for all buildings
  Widget _getLoadedRoomsContent() {
    return Column(
      children: <Widget>[
        // build slider only if there is more than 1 floor
        if (_floors.length > 1)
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
                        style: const TextStyle(fontSize: 20),
                      ),
                    ),
                    _buildSlider(
                      _floors,
                      MediaQuery.of(context).size.width * 0.6,
                    )
                  ],
                ),
              ),
            ),
          )
        else
          const SizedBox(),
        ListView.builder(
          primary: false,
          shrinkWrap: true,
          itemCount: _nearestFreeRoomsItems.length,
          itemBuilder: (context, index) {
            final room = _nearestFreeRoomsItems[index];
            return RoomItemWidget(room: room, equipments: _equipments);
          },
        )
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);
    final roomFinderState = BlocProvider.of<RoomFinderBloc>(context).state;
    if (roomFinderState is RoomFinderLoaded) {
      _equipments = roomFinderState.roomfinderData.equipments;
    } else {
      // this screen is not accessable without internet connection
      _equipments = [];
    }
    if (permission == null) {
      return _getLocationLoadingContent();
    } else if (permission == PermissionType.accepted && position != null) {
      return _getLocationLoadedContent();
    } else if (permission == PermissionType.notAsked ||
        permission == PermissionType.denied) {
      return _getLocationUninitializedContent();
    } else {
      return _getLocationLoadingErrorContent();
    }
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('currentFloor', currentFloor))
      ..add(EnumProperty<PermissionType>('permission', permission))
      ..add(DiagnosticsProperty<Position>('position', position));
  }
}
