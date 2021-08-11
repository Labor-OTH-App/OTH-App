import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/models/bus_connection/bus_line.dart';
import 'package:oth_app/models/bus_connection/bus_start_location.dart';
import 'package:oth_app/repositories/bus_connection_repository.dart';
import 'bus_connection_event.dart';
import 'bus_connection_state.dart';

class BusConnectionPlanBloc
    extends Bloc<BusConnectionPlanEvent, BusConnectionPlanState> {
  BusConnectionRepository _busConnectionRepository;

  List<BusLine> _busLine;

  BusConnectionPlanBloc() {
    _busConnectionRepository = BusConnectionRepository.instance;
    _busLine = [];
  }

  BusStartLocation _selectedBusStartLocation;

  @override
  BusConnectionPlanState get initialState => BusConnectionPlanUninitialized();

  @override
  Stream<BusConnectionPlanState> mapEventToState(
      BusConnectionPlanEvent event) async* {
    try {
      yield BusConnectionPlanLoading();
      if (event is InitBusConnectionPlan) {
        _selectedBusStartLocation =
            await _busConnectionRepository.getStoredBusStartLocation();
        this._busLine = await _busConnectionRepository
            .fetchBusLinePlan(_selectedBusStartLocation);
      } else if (event is UpdateSelectedBusStartLocation) {
        _selectedBusStartLocation = event.busStartLocation;
        _busConnectionRepository
            .storeSelectedBusStartLocation(_selectedBusStartLocation);
        this._busLine = await _busConnectionRepository
            .fetchBusLinePlan(_selectedBusStartLocation);
      }
      yield BusConnectionPlanLoaded(this._busLine);
    } catch (error, stacktrace) {
      print(error);
      print(stacktrace);
      yield BusConnectionPlanLoadingError();
    }
  }
}
