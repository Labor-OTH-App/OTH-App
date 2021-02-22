import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:oth_app/models/bus_connection/bus_start_location.dart';


abstract class BusConnectionPlanEvent extends Equatable {
  const BusConnectionPlanEvent();

  @override
  List<Object> get props => [];
}

class InitBusConnectionPlan extends BusConnectionPlanEvent {}

class UpdateSelectedDate extends BusConnectionPlanEvent{
  final DateTime date;

  UpdateSelectedDate({@required this.date});
}

class UpdateSelectedBusStartLocation extends BusConnectionPlanEvent {
  final BusStartLocation busStartLocation;

  UpdateSelectedBusStartLocation({@required this.busStartLocation});
}