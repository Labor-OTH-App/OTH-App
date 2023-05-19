import 'package:equatable/equatable.dart';
import 'package:oth_app/models/bus_connection/bus_line.dart';

abstract class BusConnectionPlanState extends Equatable {
  const BusConnectionPlanState();

  @override
  List<Object> get props => [];
}

class BusConnectionPlanUninitialized extends BusConnectionPlanState {}

class BusConnectionPlanLoaded extends BusConnectionPlanState {
  const BusConnectionPlanLoaded(this.busLine);

  final List<BusLine> busLine;
}

class BusConnectionPlanLoading extends BusConnectionPlanState {}

class BusConnectionPlanLoadingError extends BusConnectionPlanState {}
