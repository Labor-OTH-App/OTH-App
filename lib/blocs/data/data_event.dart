import 'package:equatable/equatable.dart';

abstract class DataEvent extends Equatable {
  const DataEvent();

  @override
  List<Object> get props => [];
}

class InitData extends DataEvent {}

class UpdateData extends DataEvent {}
