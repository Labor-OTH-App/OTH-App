import 'package:equatable/equatable.dart';

abstract class FacultyEvent extends Equatable {
  const FacultyEvent();

  @override
  List<Object> get props => [];
}

class InitFaculties extends FacultyEvent {}

class UpdateFaculties extends FacultyEvent {}