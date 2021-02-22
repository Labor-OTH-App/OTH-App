import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/canteen/canteen_event.dart';
import 'package:oth_app/models/bus_connection/bus_line.dart';
import 'package:oth_app/models/bus_connection/bus_start_location.dart';
import 'package:oth_app/repositories/bus_connection_repository.dart';

import 'bus_connection_event.dart';
import 'bus_connection_state.dart';


class BusConnectionPlanBloc extends Bloc<BusConnectionPlanEvent, BusConnectionPlanState> {
  BusConnectionRepository _busConnectionRepository;

  BusConnectionPlanBloc() {
    _busConnectionRepository = BusConnectionRepository.instance;
  }

  BusStartLocation _selectedBusStartLocation;
  DateTime _selectedDate;

  @override
  BusConnectionPlanState get initialState => BusConnectionPlanUninitialized();

  @override
  Stream<BusConnectionPlanState> mapEventToState(BusConnectionPlanEvent event) async* {
    try {
      yield BusConnectionPlanLoading();
      if (event is InitCanteenPlan) {
        _selectedBusStartLocation = await _busConnectionRepository.getStoredBusStartLocation();
        _selectedDate = DateTime.now();

        List<BusLine> busLine = await _busConnectionRepository.fetchBusLinePlan(_selectedBusStartLocation);

        yield BusConnectionPlanLoaded(busLine);
        yield BusConnectionPlanLoaded(busLine);
      }
      else if (event is UpdateSelectedBusStartLocation) {
        _selectedBusStartLocation = event.busStartLocation;
        _busConnectionRepository.storeSelectedBusStartLocation(_selectedBusStartLocation);

        List<BusLine> busLine = await _busConnectionRepository.fetchBusLinePlan(_selectedBusStartLocation);

        yield BusConnectionPlanLoaded(busLine);
      }
    }
    catch (error, stacktrace) {
      print(error);
      print(stacktrace);
      yield BusConnectionPlanLoadingError();
    }
  }
}