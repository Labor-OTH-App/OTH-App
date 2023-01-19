import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_bloc.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_state.dart';
import 'package:oth_app/models/roomfinder/building.dart';
import 'package:oth_app/models/roomfinder/equipment.dart';
import 'package:oth_app/models/roomfinder/room.dart';
import 'package:oth_app/widgets/loading_indicator.dart';
import 'package:oth_app/widgets/roomfinder/room_item_widget.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class RoomFinderDetailRoomsScreen extends StatefulWidget {
  static const routeName = "/roomfinder_free_rooms_screen";

  const RoomFinderDetailRoomsScreen({Key key}) : super(key: key);

  @override
  _RoomFinderDetailRoomsScreenState createState() =>
      _RoomFinderDetailRoomsScreenState();
}

class _RoomFinderDetailRoomsScreenState
    extends State<RoomFinderDetailRoomsScreen> {
  AppLocalizations _loc;
  Building buldings;
  List<Equipment> _equipments;

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);
    buldings = ModalRoute.of(context).settings.arguments;

    return BlocBuilder(
      bloc: BlocProvider.of<RoomFinderBloc>(context),
      builder: (BuildContext context, RoomFinderState state) {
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

  Widget _getLoadingContent() => Center(
          child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          LoadingIndicator(context).get(),
          const SizedBox(height: 8.0),
          Text(
            _loc.roomfinder_detail_rooms_loading,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 20),
          ),
        ],
      ));

  Widget _getErrorContent() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: Text(
          _loc.roomfinder_detail_rooms_error,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _getLoadedContent() {
    return Scaffold(
      appBar: _appBarView(),
      body: ListView(
        primary: true,
        children: <Widget>[
          _roomItemsListView(),
        ],
      ),
    );
  }

  Widget _appBarView() => AppBar(
      // show title without Gebäude if displaying nearest rooms
      // show title without Gebäude if displaying nearest rooms
      title:
          Text(buldings.letter.length > 1
          ? buldings.letter
          : '${buldings.letter} ${_loc.roomfinder_detail_rooms_building}'),
      //freeRooms.faculties.join(',').toString()
      centerTitle: true);

  Widget _roomItemsListView() => ListView.builder(
      primary: false,
      shrinkWrap: true,
      itemCount: buldings.rooms.length,
      itemBuilder: (BuildContext context, int index) {
        Room room = buldings.rooms[index];
        return RoomItemWidget(
            room: room, equipments: _equipments);
      });
}
