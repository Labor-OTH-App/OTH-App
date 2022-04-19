import 'dart:math';
import 'package:flutter/material.dart';
import 'package:location/location.dart';
import 'package:oth_app/models/roomfinder/building.dart';
import 'package:oth_app/models/roomfinder/campus.dart';
import 'package:oth_app/screens/roomfinder/roomfinder_detail_rooms_screen.dart';
import 'package:oth_app/services/location_service.dart';

// todo: error handling
class NearestRoomItemWidget extends StatelessWidget {
  NearestRoomItemWidget({Key key}) : super(key: key);

  Building _nearestRooms = Building([], 'näheste Räume', [], [], [], []);

  void _openFacultyFreeRooms(BuildContext context) {
    Navigator.pushNamed(context, RoomFinderDetailRoomsScreen.routeName,
        arguments: _nearestRooms);
  }

  Future<void> updateNearestRooms(Campus campus) async {
    LocationData _location = await LocationService().getLocation();
    print('Updating nearest rooms...');
    print('lat: ' +
        _location.latitude.toString() +
        ', long: ' +
        _location.longitude.toString() +
        ', alt: ' +
        _location.altitude.toString());

    Building nearestBuilding =
        campus.getNearestBuilding(_location.latitude, _location.longitude);

    // building not ideal class but sufficient here
    // get nearest rooms of nearest building
    _nearestRooms = Building(
        [],
        'näheste Räume',
        nearestBuilding.getNearestRooms(
            _location.latitude, _location.longitude, _location.altitude),
        [],
        [],
        []);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 30.0, left: 10.0, right: 10.0),
          child: SizedBox(
            height: 70.0,
            child: Card(
              elevation: 5,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              child: InkWell(
                onTap: () => _openFacultyFreeRooms(context),
                child: Column(
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(top: 30.0, right: 15.0),
                      child: Row(
                        children: const <Widget>[
                          Spacer(),
                          Text(
                            "näheste freie Räume",
                            textAlign: TextAlign.right,
                            maxLines: 5,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 17,
                                color: Colors.black,
                                fontWeight: FontWeight.normal),
                          ),
                          Padding(
                            padding: EdgeInsets.only(left: 8.0),
                            child: Icon(Icons.arrow_forward_ios,
                                color: Colors.black87, size: 20),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        // show title of feed
        Padding(
          padding: const EdgeInsets.only(top: 5.0, left: 10.0, right: 10.0),
          child: SizedBox(
            width: MediaQuery.of(context).size.width,
            child: Card(
              elevation: 5,
              color: Theme.of(context).primaryColor,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                child: Column(
                  children: <Widget>[
                    Row(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const <Widget>[
                          Text(
                            "näheste Räume",
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 20,
                                letterSpacing: 1.2,
                                color: Colors.white),
                          ),
                          SizedBox(),
                        ])
                  ],
                ),
              ),
            ),
          ),
        )
      ],
    );
  }
}
