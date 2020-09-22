import 'package:equatable/equatable.dart';
import 'package:oth_app/models/job_market/job_Item.dart';
import 'package:oth_app/models/job_market/job_filter.dart';

abstract class JobMarketState extends Equatable {
  JobMarketState([List props = const []]) : super(props);
}

class JobMarketUninitialized extends JobMarketState {
  @override
  String toString() => 'DataUninitialized';
}

class JobMarketLoaded extends JobMarketState {
  final List<JobItem> jobItems;
  final List<JobItem> favoriteJobItems;
  final JobFilter jobFilter;

  JobMarketLoaded(this.jobItems, this.favoriteJobItems, this.jobFilter);

  @override
  String toString() =>
      'JobMarketLoaded { Data: ${jobItems.toString()} ${jobFilter.toString()} ${favoriteJobItems.toString()}} ';
}

class JobMarketLoading extends JobMarketState {
  @override
  String toString() => 'JobMarketLoading';
}

class JobMarketFailed extends JobMarketState {
  @override
  String toString() => 'JobMarketFailed';
}
