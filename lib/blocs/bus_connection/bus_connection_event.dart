import 'package:equatable/equatable.dart';
import 'package:oth_app/models/bus_connection/bus_start_location.dart';

abstract class BusConnectionPlanEvent extends Equatable {
  const BusConnectionPlanEvent();

  @override
  List<Object> get props => [];
}

class InitBusConnectionPlan extends BusConnectionPlanEvent {}

class UpdateSelectedBusStartLocation extends BusConnectionPlanEvent {
  const UpdateSelectedBusStartLocation(this._busStartLocation);

  final BusStartLocation _busStartLocation;

  BusStartLocation get busStartLocation => _busStartLocation;
}
