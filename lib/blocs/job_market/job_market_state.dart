import 'package:equatable/equatable.dart';
import 'package:oth_app/models/job_market/job_item.dart';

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

  final int newItemCount;

  const JobMarketLoaded(
    this.jobItems,
    this.favoriteJobItems,
    this.newItemCount,
  );

  @override
  String toString() => 'JobMarketLoaded { Data: ${jobItems.toString()} '
      '${favoriteJobItems.toString()}} ';
}

class JobMarketLoading extends JobMarketState {
  @override
  String toString() => 'JobMarketLoading';
}

class JobMarketFailed extends JobMarketState {
  @override
  String toString() => 'JobMarketFailed';
}
