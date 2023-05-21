import 'package:equatable/equatable.dart';
import 'package:oth_app/models/canteen/food.dart';

abstract class CanteenPlanState extends Equatable {
  const CanteenPlanState();

  @override
  List<Object> get props => [];
}

class CanteenPlanUninitialized extends CanteenPlanState {}

class CanteenPlanLoading extends CanteenPlanState {}

class CanteenPlanLoaded extends CanteenPlanState {
  const CanteenPlanLoaded(this._food);

  final List<Food> _food;

  List<Food> get food => _food;
}

class CanteenPlanLoadingError extends CanteenPlanState {}
