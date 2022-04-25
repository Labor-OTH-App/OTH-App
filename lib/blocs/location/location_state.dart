import 'package:equatable/equatable.dart';

abstract class LocationState extends Equatable {
  const LocationState();

  @override
  List<Object> get props => [];
}

class LocationUninitialized extends LocationState {}

class LocationInitializing extends LocationState {}

class LocationInitialized extends LocationState {}

class LocationLoading extends LocationState {}

class LocationLoaded extends LocationState {
  final double _latitude, _longitude, _altitude;

  const LocationLoaded(this._latitude, this._longitude, this._altitude);

  double get latitude => _latitude;
  double get longitude => _longitude;
  double get altitude => _altitude;
}

class LocationInitializingError extends LocationState {}

class LocationLoadingError extends LocationState {}
