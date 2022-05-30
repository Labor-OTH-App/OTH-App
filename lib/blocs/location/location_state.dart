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
  final double _latitude, _longitude;

  const LocationLoaded(this._latitude, this._longitude);

  double get latitude => _latitude;
  double get longitude => _longitude;
}

class LocationInitializingError extends LocationState {}

class LocationLoadingError extends LocationState {}
