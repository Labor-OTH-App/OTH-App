import 'package:location/location.dart';

// singleton class
class LocationService {
  final Location _location = Location();
  bool _serviceEnabled;
  PermissionStatus _permissionStatus;

  factory LocationService() {
    return _locationService;
  }
  static final LocationService _locationService = LocationService._();
  LocationService._();

  // returns true if service is enabled and permission is granted
  Future<bool> initLocationService() async {
    await _checkServiceEnabled();
    await _checkPermissionGranted();
    //todo?: grantedLimited
    if (_serviceEnabled && _permissionStatus == PermissionStatus.granted) {
      return true;
    }

    return false;
  }

  // check and request location service turned on on phone
  Future<void> _checkServiceEnabled() async {
    _serviceEnabled = await _location.serviceEnabled();
    if (!_serviceEnabled) await _location.requestService();
  }

  // check and request access on location services
  Future<void> _checkPermissionGranted() async {
    // do not check if service is not enabled
    if (!_serviceEnabled) return;
    _permissionStatus = await _location.hasPermission();
    if (_permissionStatus == PermissionStatus.denied) {
      _permissionStatus = await _location.requestPermission();
    }
  }

  Future<LocationData> getLocation() async {
    // check everytime in case service is disabled after init
    await _checkServiceEnabled();
    // service on phone not enabled
    if (!_serviceEnabled) throw Exception('Location service not enabled');
    return _location.getLocation();
  }
}
