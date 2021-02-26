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

  static const recentSelectedBusStartLocation = "SELECTED_BUS_START_LOCATION";

  SharedPreferences _prefs;

  List<BusStartLocation> getBusStartLocations() => [
    //BusStartLocation(id: 195, name: "Seybothstraße"),
    //BusStartLocation(id: 4014030, name: "Test Bayern Fahrplan"),
    BusStartLocation(id: 4014080, name: "Universität Regensburg"),
    BusStartLocation(id: 4014030, name: "Techcampus / OTH"),
    BusStartLocation(id: 4014025, name: "OTH Regensburg"),
    BusStartLocation(id: 4015016, name: "Prüfening"),
  ];

  Future<List<BusLine>> fetchBusLinePlan(BusStartLocation busStartLocation) async {
    return _busConnectionService.fetchBusLinePlan(busStartLocation);
  }

  Future<void> storeSelectedBusStartLocation(BusStartLocation busStartLocation) async {
    if (_prefs == null) _prefs = await SharedPreferences.getInstance();

    _prefs.setInt(recentSelectedBusStartLocation, busStartLocation.id);
  }

  Future<BusStartLocation> getStoredBusStartLocation() async {
    if (_prefs == null) _prefs = await SharedPreferences.getInstance();

    var busStartLocations = getBusStartLocations();

    if (_prefs.containsKey(recentSelectedBusStartLocation)) {
      var storedBusStartLocationId = _prefs.getInt(recentSelectedBusStartLocation);

      return busStartLocations.firstWhere((busStartLocation) => busStartLocation.id == storedBusStartLocationId, orElse: () => busStartLocations.first);
    }
    else
      return busStartLocations.first;
  }
}