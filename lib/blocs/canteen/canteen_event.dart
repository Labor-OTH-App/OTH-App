import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:oth_app/models/canteen/canteen.dart';

abstract class CanteenPlanEvent extends Equatable {
  const CanteenPlanEvent();

  @override
  List<Object> get props => [];
}

class InitCanteenPlan extends CanteenPlanEvent {}

class UpdateSelectedDate extends CanteenPlanEvent {

  const UpdateSelectedDate({@required this.date});
  final DateTime date;
}

class UpdateSelectedCanteen extends CanteenPlanEvent {

  const UpdateSelectedCanteen({@required this.canteen});
  final Canteen canteen;
}
