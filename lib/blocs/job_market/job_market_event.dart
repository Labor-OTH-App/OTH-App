import 'package:equatable/equatable.dart';
import 'package:oth_app/models/job_market/job_Item.dart';
import 'package:oth_app/models/job_market/job_filter.dart';
import 'package:oth_app/models/job_market/job_filter_options.dart';
import 'package:oth_app/models/job_market/job_location.dart';

abstract class JobMarketEvent extends Equatable {
  const JobMarketEvent();

  @override
  List<Object> get props => [];
}

class InitJobMarket extends JobMarketEvent {}

class UpdateJobMarket extends JobMarketEvent {
  final String faculty;
  final List<int> type;
  final List<int> industry;
  final String text;
  final String country;
  final String company;
  final JobLocation location;
  final DateTime since;
  final int max;

  // Make it possible to pass the set filters to the event to fetch them later in the BloC
  UpdateJobMarket(
      {this.faculty: '',
      this.type,
      this.industry,
      this.text: '',
      this.country: '',
      this.company: '',
      this.location,
      this.since,
      this.max = 20});
}

class UpdateFavouriteStatus extends JobMarketEvent{
  final JobItem jobItem;

  UpdateFavouriteStatus(this.jobItem);
}

class DeleteFavourites extends JobMarketEvent{}

class UpdateSelectedJobFilter extends JobMarketEvent{
  final JobFilter jobFilter;

  UpdateSelectedJobFilter(this.jobFilter);
}