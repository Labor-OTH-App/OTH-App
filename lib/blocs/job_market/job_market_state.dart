import 'package:equatable/equatable.dart';
import 'package:oth_app/models/job_market/job_item.dart';

abstract class JobMarketState extends Equatable {
  const JobMarketState();

  @override
  List<Object> get props => [];
}

class JobMarketUninitialized extends JobMarketState {}

class JobMarketLoaded extends JobMarketState {
  const JobMarketLoaded(
    this.jobItems,
    this.favoriteJobItems,
    this.newItemCount,
  );

  final List<JobItem> jobItems;
  final List<JobItem> favoriteJobItems;
  final int newItemCount;

  @override
  List<Object> get props => [jobItems, favoriteJobItems, newItemCount];
}

class JobMarketLoading extends JobMarketState {}

class JobMarketLoadingError extends JobMarketState {}
