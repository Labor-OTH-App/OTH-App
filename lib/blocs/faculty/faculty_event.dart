import 'package:equatable/equatable.dart';

abstract class FacultyEvent extends Equatable {
  const FacultyEvent();

  @override
  List<Object> get props => [];
}

class InitFaculty extends FacultyEvent {}

class UpdateFaculty extends FacultyEvent {}
