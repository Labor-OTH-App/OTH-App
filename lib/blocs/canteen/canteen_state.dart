import 'package:equatable/equatable.dart';
import 'package:oth_app/models/canteen/canteen.dart';
import 'package:oth_app/models/canteen/food.dart';


abstract class CanteenPlanState extends Equatable {
  const CanteenPlanState();

  @override
  List<Object> get props => [];
}

class CanteenPlanUninitialized extends CanteenPlanState {}

class CanteenPlanLoading extends CanteenPlanState {}

class CanteenPlanLoaded extends CanteenPlanState {
  final List<Food> food;

  CanteenPlanLoaded(this.food);

  @override
  List<Object> get props => [food];
}

class CanteenPlanLoadingError extends CanteenPlanState {}


