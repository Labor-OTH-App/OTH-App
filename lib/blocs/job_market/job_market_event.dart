import 'package:equatable/equatable.dart';
import 'package:oth_app/models/job_market/job_filter_options.dart';
import 'package:oth_app/models/job_market/job_item.dart';
import 'package:oth_app/models/job_market/job_location.dart';
import 'package:oth_app/models/meta/faculty.dart';

abstract class JobMarketEvent extends Equatable {
  const JobMarketEvent();

  @override
  List<Object> get props => [];
}

class InitJobMarket extends JobMarketEvent {}

class UpdateJobMarket extends JobMarketEvent {
  // Make it possible to pass the set filters to the event to fetch them later
  // in the BloC
  const UpdateJobMarket({
    this.faculty,
    this.types,
    this.industries,
    this.jobTitle = '',
    this.country = '',
    this.company = '',
    this.location,
    this.since,
    this.max = 20,
  });

  final Faculty faculty;
  final List<JobType> types;
  final List<JobIndustry> industries;
  final String jobTitle;
  final String country;
  final String company;
  final JobLocation location;
  final DateTime since;
  final int max;

  @override
  List<Object> get props => [
        faculty,
        types,
        industries,
        jobTitle,
        country,
        company,
        location,
        since,
        max,
      ];
}

class UpdateFavoriteStatus extends JobMarketEvent {
  const UpdateFavoriteStatus(this.jobItem);

  final JobItem jobItem;

  @override
  List<Object> get props => [jobItem];
}

class DeleteFavorites extends JobMarketEvent {}
