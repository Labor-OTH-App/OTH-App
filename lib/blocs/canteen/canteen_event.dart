import 'package:equatable/equatable.dart';
import 'package:oth_app/models/canteen/canteen.dart';

abstract class CanteenPlanEvent extends Equatable {
  const CanteenPlanEvent();

  @override
  List<Object> get props => [];
}

class InitCanteenPlan extends CanteenPlanEvent {}

class UpdateSelectedDate extends CanteenPlanEvent {
  const UpdateSelectedDate(this.date);

  final DateTime date;

  @override
  List<Object> get props => [date];
}

class UpdateSelectedCanteen extends CanteenPlanEvent {
  const UpdateSelectedCanteen(this.canteen);

  final Canteen canteen;

  @override
  List<Object> get props => [canteen];
}
