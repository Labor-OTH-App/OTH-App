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
  final DateTime date;

  const UpdateSelectedDate({@required this.date});
}

class UpdateSelectedCanteen extends CanteenPlanEvent {
  final Canteen canteen;

  const UpdateSelectedCanteen({@required this.canteen});
}
