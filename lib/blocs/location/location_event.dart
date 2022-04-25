import 'package:equatable/equatable.dart';

abstract class LocationEvent extends Equatable {
  const LocationEvent();

  @override
  List<Object> get props => [];
}

class InitLocation extends LocationEvent {}

class GetLocation extends LocationEvent {}
