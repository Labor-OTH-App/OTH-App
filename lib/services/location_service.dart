import 'package:geolocator/geolocator.dart';
import 'package:oth_app/logger/logger.dart';

enum PermissionType {
  notAsked,
  denied,
  accepted,
}

class LocationService {
  // returns true if service is enabled and permission is granted
  Future<PermissionType> initLocationService() async {
    AppLogger.i('in initLocation');
    bool serviceEnabled;
    LocationPermission permission;
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return PermissionType.notAsked;
    }
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return PermissionType.denied;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      return PermissionType.denied;
    }
    return PermissionType.accepted;
  }

  Future<Position> getLocation() async =>
      Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
}
