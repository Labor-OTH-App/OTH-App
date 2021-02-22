import 'package:equatable/equatable.dart';
import 'package:oth_app/models/bus_connection/bus_line.dart';
import 'package:oth_app/models/canteen/food.dart';


abstract class BusConnectionPlanState extends Equatable {
  const BusConnectionPlanState();

  @override
  List<Object> get props => [];
}

class BusConnectionPlanUninitialized extends BusConnectionPlanState {}

class BusConnectionPlanLoading extends BusConnectionPlanState {}

class BusConnectionPlanLoaded extends BusConnectionPlanState {
  final List<BusLine> busLine;

  BusConnectionPlanLoaded(this.busLine);

  @override
  List<Object> get props => [busLine];
}

class BusConnectionPlanLoadingError extends BusConnectionPlanState {}
