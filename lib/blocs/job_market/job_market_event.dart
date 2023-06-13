import 'package:equatable/equatable.dart';
import 'package:oth_app/models/job_market/job_filter.dart';
import 'package:oth_app/models/job_market/job_item.dart';

abstract class JobMarketEvent extends Equatable {
  const JobMarketEvent();

  @override
  List<Object> get props => [];
}

class InitJobMarket extends JobMarketEvent {}

class UpdateJobMarket extends JobMarketEvent {
  // Make it possible to pass the set filters to the event to fetch them later
  // in the BloC
  const UpdateJobMarket({this.jobFilter});

  final JobFilter jobFilter;

  @override
  List<Object> get props => [jobFilter];
}

class UpdateFavoriteStatus extends JobMarketEvent {
  const UpdateFavoriteStatus(this.jobItem);

  final JobItem jobItem;

  @override
  List<Object> get props => [jobItem];
}

class DeleteFavorites extends JobMarketEvent {}
