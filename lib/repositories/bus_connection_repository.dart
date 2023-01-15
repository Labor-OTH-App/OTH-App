import 'dart:async';

import 'package:oth_app/models/bus_connection/bus_line.dart';
import 'package:oth_app/models/bus_connection/bus_start_location.dart';
import 'package:oth_app/services/bus_connection_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BusConnectionRepository {
  BusConnectionService _busConnectionService;

  BusConnectionRepository._() {
    _busConnectionService = BusConnectionService();
  }

  static final BusConnectionRepository instance = BusConnectionRepository._();

  static const recentSelectedBusStartLocation = 'SELECTED_BUS_START_LOCATION';

  SharedPreferences _prefs;

  List<BusStartLocation> getBusStartLocations() => [
        BusStartLocation(id: 4014025, name: 'OTH Regensburg'),
        BusStartLocation(id: 4015016, name: 'Prüfening'),
        BusStartLocation(id: 4014030, name: 'Techcampus / OTH'),
        BusStartLocation(id: 4014080, name: 'Universität Regensburg'),
      ];

  Future<List<BusLine>> fetchBusLinePlan(
    BusStartLocation busStartLocation,
  ) async =>
      _busConnectionService.fetchBusLinePlan(busStartLocation);

  Future<void> storeSelectedBusStartLocation(
    BusStartLocation busStartLocation,
  ) async {
    _prefs ??= await SharedPreferences.getInstance();

    unawaited(
      _prefs.setInt(recentSelectedBusStartLocation, busStartLocation.id),
    );
  }

  Future<BusStartLocation> getStoredBusStartLocation() async {
    _prefs ??= await SharedPreferences.getInstance();

    final busStartLocations = getBusStartLocations();

    if (_prefs.containsKey(recentSelectedBusStartLocation)) {
      final storedBusStartLocationId =
          _prefs.getInt(recentSelectedBusStartLocation);

      return busStartLocations.firstWhere(
        (busStartLocation) => busStartLocation.id == storedBusStartLocationId,
        orElse: () => busStartLocations.first,
      );
    } else {
      return busStartLocations.first;
    }
  }
}
