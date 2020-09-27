import 'package:equatable/equatable.dart';
import 'package:oth_app/models/job_market/job_Item.dart';
import 'package:oth_app/models/job_market/job_filter.dart';
import 'package:oth_app/models/job_market/job_filter_options.dart';

abstract class JobMarketState extends Equatable {
  const JobMarketState();

  @override
  List<Object> get props => [];
}

class JobMarketUninitialized extends JobMarketState {
  @override
  String toString() => 'DataUninitialized';
}

class JobMarketLoaded extends JobMarketState {
  final List<JobItem> jobItems;
  final List<JobItem> favoriteJobItems;
  final JobFilterOptions jobFilter;
  final JobFilter selectedFilter;

  JobMarketLoaded(this.jobItems, this.favoriteJobItems, this.jobFilter, this.selectedFilter);

  @override
  String toString() =>
      'JobMarketLoaded { Data: ${jobItems.toString()} ${jobFilter.toString()} ${favoriteJobItems.toString()} ${selectedFilter.toString()}} ';
}

class JobMarketLoading extends JobMarketState {
  @override
  String toString() => 'JobMarketLoading';
}

class JobMarketFailed extends JobMarketState {
  @override
  String toString() => 'JobMarketFailed';
}
