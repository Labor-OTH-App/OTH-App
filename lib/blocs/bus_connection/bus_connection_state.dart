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

class BusConnectionPlanLoading extends BusConnectionPlanState {
  @override
  String toString() => 'BusConnectionPlanLoading';
}

class BusConnectionPlanLoaded extends BusConnectionPlanState {
  final List<BusLine> busLine;
  BusConnectionPlanLoaded(this.busLine);

  @override
  List<Object> get props => [busLine];
}

class BusConnectionPlanLoadingError extends BusConnectionPlanState {}
