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
    this._jobItems,
    this._favoriteJobItems,
    this._newItemCount,
  );

  final List<JobItem> _jobItems;
  final List<JobItem> _favoriteJobItems;
  final int _newItemCount;

  List<JobItem> get favoriteJobItems => _favoriteJobItems;

  int get newItemCount => _newItemCount;

  List<JobItem> get jobItems => _jobItems;
}

class JobMarketLoading extends JobMarketState {}

class JobMarketLoadingError extends JobMarketState {}
