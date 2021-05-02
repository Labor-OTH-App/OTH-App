import 'package:equatable/equatable.dart';
import 'package:oth_app/models/bus_connection/bus_line.dart';

abstract class BusConnectionPlanState extends Equatable {
  const BusConnectionPlanState();

  @override
  List<Object> get props => [];
}

class BusConnectionPlanUninitialized extends BusConnectionPlanState {
  @override
  String toString() => 'DataUninitialized';
}

class BusConnectionPlanLoaded extends BusConnectionPlanState {
  final List<BusLine> busLine;

  BusConnectionPlanLoaded(this.busLine);

  @override
  String toString() =>
      'BusLineLoaded { Data: ${this.busLine.toString()}} ';
}

class BusConnectionPlanLoading extends BusConnectionPlanState {
  @override
  String toString() => 'BusConnectionPlanLoading';
}

class BusConnectionPlanLoadingError extends BusConnectionPlanState {}
