import 'package:equatable/equatable.dart';
import 'package:oth_app/models/canteen/canteen.dart';

abstract class CanteenPlanEvent extends Equatable {
  const CanteenPlanEvent();

  @override
  List<Object> get props => [];
}

class InitCanteenPlan extends CanteenPlanEvent {}

class UpdateSelectedDate extends CanteenPlanEvent {
  const UpdateSelectedDate(this._date);

  final DateTime _date;

  DateTime get date => _date;
}

class UpdateSelectedCanteen extends CanteenPlanEvent {
  const UpdateSelectedCanteen(this._canteen);

  final Canteen _canteen;

  Canteen get canteen => _canteen;
}
