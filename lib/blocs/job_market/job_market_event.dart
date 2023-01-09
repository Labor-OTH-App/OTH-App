import 'package:equatable/equatable.dart';
import 'package:oth_app/models/job_market/job_item.dart';
import 'package:oth_app/models/job_market/job_location.dart';

abstract class JobMarketEvent extends Equatable {
  const JobMarketEvent();

  @override
  List<Object> get props => [];
}

class InitJobMarket extends JobMarketEvent {}

class UpdateJobMarket extends JobMarketEvent {

  // Make it possible to pass the set filters to the event to fetch them later in the BloC
  const UpdateJobMarket(
      {this.faculty = '',
      this.type,
      this.industries,
      this.jobTitle = '',
      this.country = '',
      this.company = '',
      this.location,
      this.since,
      this.max = 20});
  final String faculty;
  final List<int> type;
  final List<int> industries;
  final String jobTitle;
  final String country;
  final String company;
  final JobLocation location;
  final DateTime since;
  final int max;
}

class UpdateFavouriteStatus extends JobMarketEvent {

  const UpdateFavouriteStatus(this.jobItem);
  final JobItem jobItem;
}

class DeleteFavourites extends JobMarketEvent {}
