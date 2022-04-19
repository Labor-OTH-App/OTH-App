import 'package:location/location.dart';

// singleton class
class LocationService {
  final Location _location = Location();
  bool _serviceEnabled;
  PermissionStatus _permissionStatus;
  bool _initializedSuccessfully;

  factory LocationService() {
    return _locationService;
  }
  static final LocationService _locationService = LocationService._();
  LocationService._();

  void initLocationService() async {
    await _checkServiceEnabled();
    await _checkPermissionGranted();
    //todo: grantedLimited
    if (_serviceEnabled && _permissionStatus == PermissionStatus.granted) {
      _initializedSuccessfully = true;
    }
  }

  // check and request location service turned on on phone
  Future<void> _checkServiceEnabled() async {
    // pass check if already done
    // if (_serviceEnabled) return;

    _serviceEnabled = await _location.serviceEnabled();
    if (!_serviceEnabled) await _location.requestService();
    //todo: handle service still not enabled
  }

  // check and request access on location services
  Future<void> _checkPermissionGranted() async {
    // do not check if service is not enabled
    if (!_serviceEnabled) return;
    _permissionStatus = await _location.hasPermission();
    if (_permissionStatus == PermissionStatus.denied) {
      _permissionStatus = await _location.requestPermission();
    }
    //todo: handle permission not granted
  }

  //todo: what if location services gets turned off after init
  Future<LocationData> getLocation() async {
    if (_initializedSuccessfully) return await _location.getLocation();

    // when location can't be accessed for whatever reason
    return null;
  }
}
