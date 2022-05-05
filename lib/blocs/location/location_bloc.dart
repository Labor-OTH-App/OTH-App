import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:location/location.dart';
import 'package:oth_app/blocs/location/location_event.dart';
import 'package:oth_app/blocs/location/location_state.dart';
import 'package:oth_app/services/location_service.dart';

class LocationBloc extends Bloc<LocationEvent, LocationState> {
  LocationService _locationService;
  LocationBloc() {
    _locationService = LocationService();
  }

  @override
  LocationState get initialState => LocationUninitialized();

  @override
  Stream<LocationState> mapEventToState(LocationEvent event) async* {
    if (event is InitLocation) {
      yield LocationInitializing();
      bool initSuccessful = await _locationService.initLocationService();
      if (initSuccessful) {
        yield LocationInitialized();
      } else {
        yield LocationInitializingError();
      }
    }

    if (event is GetLocation) {
      yield LocationLoading();
      try {
        LocationData locationData = await _locationService.getLocation();
        // todo: use this when altitude is required
        /*
        yield LocationLoaded(locationData.latitude, locationData.longitude,
            locationData.altitude);
        */
        // todo: remove this when altitude is required
        yield LocationLoaded(locationData.latitude, locationData.longitude, 0);
      } catch (e) {
        print(e);
        yield LocationLoadingError();
      }
    }
  }
}
