import 'package:geolocator/geolocator.dart';
import 'package:oth_app/logger/logger.dart';

enum PermissionType {
  not_asked,
  denied,
  accepted,
}

class LocationService {
  // returns true if service is enabled and permission is granted
  Future<PermissionType> initLocationService() async {
    AppLogger.i('in initLocation');
    PermissionType _type;
    bool _serviceEnabled;
    LocationPermission permission;
    _serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!_serviceEnabled) {
      _type = PermissionType.not_asked;
      return _type;
    }
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        _type = PermissionType.denied;
        return _type;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      _type = PermissionType.denied;
      return _type;
    }
    _type = PermissionType.accepted;
    return _type;
  }

  Future<Position> getLocation() async {
    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
    return position;
  }
}
