import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/meta/meta_bloc.dart';
import 'package:oth_app/blocs/meta/meta_state.dart';
import 'package:oth_app/models/roomfinder/building.dart';
import 'package:oth_app/models/roomfinder/equipment.dart';
import 'package:oth_app/models/roomfinder/room.dart';
import 'package:oth_app/widgets/loading_indicator.dart';
import 'package:oth_app/widgets/roomfinder/room_item_widget.dart';

class RoomFinderDetailRoomsScreen extends StatefulWidget {
  static const routeName = "/roomfinder_free_rooms_screen";

  const RoomFinderDetailRoomsScreen({Key key}) : super(key: key);

  @override
  _RoomFinderDetailRoomsScreenState createState() =>
      _RoomFinderDetailRoomsScreenState();
}

class _RoomFinderDetailRoomsScreenState
    extends State<RoomFinderDetailRoomsScreen> {
  Building buldings;
  List<Equipment> _equipments;

  @override
  Widget build(BuildContext context) {
    buldings = ModalRoute.of(context).settings.arguments;

    return BlocBuilder(
      bloc: BlocProvider.of<MetaDataBloc>(context),
      builder: (BuildContext context, MetaDataState state) {
        if (state is MetaDataUninitialized) {
          return _getLoadingContent();
        } else if (state is MetaDataLoading) {
          return _getLoadingContent();
        } else if (state is MetaDataLoaded) {
          _equipments = state.metaData.equipments;
          return _getLoadedContent();
        } else if (state is MetaDataLoadingError) {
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
          const Text(
            "Räume werden geladen..",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20),
          ),
        ],
      ));

  Widget _getErrorContent() {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Center(
        child: Text(
          "Ups! Beim Laden der Daten ist leider ein Fehler aufgetreten.\nBist du mit dem Internet verbunden?\nProbiere es ansonsten bitte später nochmal.",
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
      title: Text(buldings.letter.length > 1
          ? buldings.letter
          : buldings.letter + " GEBÄUDE"),
      //freeRooms.faculties.join(',').toString()
      centerTitle: true);

  Widget _roomItemsListView() => ListView.builder(
      primary: false,
      shrinkWrap: true,
      itemCount: buldings.rooms.length,
      itemBuilder: (BuildContext context, int index) {
        Room room = buldings.rooms[index];
        var plan = buldings.plans
            .firstWhere((plan) => plan.floor == room.floor, orElse: () => null);
        var planUrl = plan?.url;
        return RoomItemWidget(
            room: room, equipments: _equipments, planUrl: planUrl);
      });
}
